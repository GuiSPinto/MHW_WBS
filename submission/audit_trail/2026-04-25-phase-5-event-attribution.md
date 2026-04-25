# NCC Pipeline — Plan 5: Event Attribution (GAM De-forcing)

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Apply the conditional event attribution framework (Shepherd 2018, Philip 2020) to individual MHW episodes. Quantify what fraction of cumulative-intensity exceedance is anthropogenically forced via GAM-based de-forcing. Headline result: PR and FAR for E2 ≥ 150 °C-days threshold on SD22 bottom water (per outline §2.4); also produce per-series and per-threshold-grid sensitivity.

**Architecture:** Annual cumulative MHW intensity (E2) per series → fit GAM with smooth `s(year, k=8)` REML → de-forced residuals + early-period mean as counterfactual → compare exceedance frequencies in factual (2014–2024) vs counterfactual periods → bootstrap CI with continuity correction.

**Tech Stack:** Existing R stack plus `mgcv` (GAM).

**Spec covered:** Phase 2.6 of design spec. Implements Methods §4.5 of paper outline.

**Working directory:** `/Users/christianmollmann/Documents/Papers/Gui/final_analyses/ncc_pipeline/`

**Depends on:** `phase-4-probabilistic-eva-lock` git tag (consumes `mhw_events_list`).

---

## Task 1: Add `mgcv` (already in base R, but ensure renv tracks it)

- [ ] **Step 1.1: Ensure mgcv in renv**

```bash
cd /Users/christianmollmann/Documents/Papers/Gui/final_analyses/ncc_pipeline
R --no-save -e 'renv::install("mgcv", prompt = FALSE); renv::snapshot(prompt = FALSE)'
```

- [ ] **Step 1.2: Commit**

```bash
git add renv.lock
git commit -m "chore: add mgcv to renv for event attribution GAM"
```

---

## Task 2: Event attribution module

**Files:**
- Create: `R/04_event_attribution.R`
- Test: `tests/testthat/test-event-attribution.R`

- [ ] **Step 2.1: Write `R/04_event_attribution.R`**

```r
library(tidyverse)
library(mgcv)

#' Compute annual cumulative MHW intensity (E2, °C-days) per series-year
#' from heatwaveR events.
annual_e2 <- function(events) {
  if (nrow(events) == 0L) return(tibble::tibble())
  events |>
    dplyr::mutate(year = lubridate::year(.data$date_start)) |>
    dplyr::group_by(.data$year) |>
    dplyr::summarise(e2_cdays = sum(.data$intensity_cumulative, na.rm = TRUE),
                     n_events = dplyr::n(),
                     .groups = "drop")
}

#' Fit GAM with smooth s(year, k) and REML; return de-forced annual values.
#' De-forced = residuals + early_period mean. Conceptually: "what would E2 look
#' like if the secular trend weren't there?"
gam_deforce <- function(annual_df, k = 8, early_period = c(1982, 2000)) {
  if (nrow(annual_df) < 15L) return(NULL)
  annual_df <- annual_df |> dplyr::arrange(.data$year)
  fit <- mgcv::gam(e2_cdays ~ s(year, k = k), data = annual_df, method = "REML")
  fitted <- stats::predict(fit, newdata = annual_df)
  resid <- annual_df$e2_cdays - fitted
  early_mean <- mean(annual_df$e2_cdays[annual_df$year >= early_period[1] &
                                          annual_df$year <= early_period[2]],
                     na.rm = TRUE)
  annual_df |>
    dplyr::mutate(
      fitted_trend = as.numeric(fitted),
      e2_deforced = early_mean + resid
    )
}

#' Continuity-corrected (Haldane-Anscombe) probability estimate.
haldane_anscombe <- function(x, n) (x + 0.5) / (n + 1)

#' Compute PR + FAR for E2 exceedance at a single threshold.
#' Factual: actual E2 in factual_period exceeding threshold.
#' Counterfactual: de-forced E2 in same period exceeding threshold.
pr_far_e2_one <- function(deforced_df, threshold, factual_period) {
  fact <- deforced_df |> dplyr::filter(.data$year >= factual_period[1],
                                         .data$year <= factual_period[2])
  n_fact <- nrow(fact)
  x_fact <- sum(fact$e2_cdays > threshold, na.rm = TRUE)
  x_cf   <- sum(fact$e2_deforced > threshold, na.rm = TRUE)
  p1 <- haldane_anscombe(x_fact, n_fact)
  p0 <- haldane_anscombe(x_cf, n_fact)
  pr <- p1 / p0
  far <- 1 - p0 / p1
  list(threshold = threshold, n = n_fact,
       x_factual = x_fact, x_counterfactual = x_cf,
       p1 = p1, p0 = p0, pr = pr, far = far)
}

#' Bootstrap PR/FAR by resampling annual E2 values (years).
bootstrap_pr_far <- function(deforced_df, threshold, factual_period,
                             n_boot = 5000, seed = 20260424) {
  set.seed(seed)
  fact <- deforced_df |> dplyr::filter(.data$year >= factual_period[1],
                                         .data$year <= factual_period[2])
  n <- nrow(fact)
  pr_boot <- numeric(n_boot)
  far_boot <- numeric(n_boot)
  for (b in seq_len(n_boot)) {
    idx <- sample.int(n, n, replace = TRUE)
    boot <- fact[idx, ]
    x_fact <- sum(boot$e2_cdays > threshold, na.rm = TRUE)
    x_cf   <- sum(boot$e2_deforced > threshold, na.rm = TRUE)
    p1 <- haldane_anscombe(x_fact, n)
    p0 <- haldane_anscombe(x_cf, n)
    pr_boot[b]  <- p1 / p0
    far_boot[b] <- 1 - p0 / p1
  }
  list(
    pr_ci = stats::quantile(pr_boot, c(0.025, 0.975), na.rm = TRUE),
    far_ci = stats::quantile(far_boot, c(0.025, 0.975), na.rm = TRUE)
  )
}

#' PR + FAR across a threshold grid for one series.
threshold_sensitivity <- function(deforced_df, threshold_grid, factual_period,
                                  n_boot = 5000) {
  purrr::map_dfr(threshold_grid, function(thr) {
    pf <- pr_far_e2_one(deforced_df, thr, factual_period)
    boot <- bootstrap_pr_far(deforced_df, thr, factual_period, n_boot)
    tibble::tibble(
      threshold = thr,
      n = pf$n,
      x_factual = pf$x_factual,
      x_counterfactual = pf$x_counterfactual,
      pr = pf$pr, pr_ci_lower = unname(boot$pr_ci[1]),
      pr_ci_upper = unname(boot$pr_ci[2]),
      far = pf$far, far_ci_lower = unname(boot$far_ci[1]),
      far_ci_upper = unname(boot$far_ci[2])
    )
  })
}

#' Run event attribution for all series.
run_event_attribution_all <- function(events_per_series, gam_k, gam_method,
                                       e2_threshold_main, e2_threshold_grid,
                                       n_boot, factual_period, early_period) {
  thr_grid <- seq(e2_threshold_grid[1], e2_threshold_grid[2], by = e2_threshold_grid[3])

  per_series_main <- list()
  per_series_grid <- list()
  per_series_deforced <- list()

  for (sid in names(events_per_series)) {
    events <- events_per_series[[sid]]
    ann <- annual_e2(events)
    if (nrow(ann) < 15L) next
    df_def <- gam_deforce(ann, k = gam_k, early_period = early_period)
    if (is.null(df_def)) next

    df_def$series_id <- sid
    per_series_deforced[[sid]] <- df_def

    main <- pr_far_e2_one(df_def, e2_threshold_main, factual_period)
    boot_main <- bootstrap_pr_far(df_def, e2_threshold_main, factual_period, n_boot)
    per_series_main[[sid]] <- tibble::tibble(
      series_id = sid,
      threshold = e2_threshold_main,
      n = main$n, x_factual = main$x_factual, x_counterfactual = main$x_counterfactual,
      pr = main$pr, pr_ci_lower = unname(boot_main$pr_ci[1]),
      pr_ci_upper = unname(boot_main$pr_ci[2]),
      far = main$far, far_ci_lower = unname(boot_main$far_ci[1]),
      far_ci_upper = unname(boot_main$far_ci[2])
    )

    grid <- threshold_sensitivity(df_def, thr_grid, factual_period, n_boot = max(500, n_boot %/% 5))
    grid$series_id <- sid
    per_series_grid[[sid]] <- grid
  }

  list(
    main = dplyr::bind_rows(per_series_main),
    grid = dplyr::bind_rows(per_series_grid),
    deforced = dplyr::bind_rows(per_series_deforced)
  )
}

write_event_attribution <- function(ea_result, paths) {
  for (p in paths) dir.create(dirname(p), recursive = TRUE, showWarnings = FALSE)
  readr::write_csv(ea_result$main, paths$main)
  readr::write_csv(ea_result$grid, paths$grid)
  readr::write_csv(ea_result$deforced, paths$deforced)
  paths
}
```

- [ ] **Step 2.2: Write tests**

```r
library(testthat)
library(here)
source(here("R", "04_event_attribution.R"))

test_that("annual_e2 sums cumulative intensity by year", {
  events <- tibble::tibble(
    date_start = as.Date(c("2010-06-01", "2010-08-15", "2011-07-01")),
    intensity_cumulative = c(50, 30, 100)
  )
  out <- annual_e2(events)
  expect_equal(nrow(out), 2L)
  expect_equal(out$e2_cdays[out$year == 2010], 80)
  expect_equal(out$e2_cdays[out$year == 2011], 100)
})

test_that("haldane_anscombe correctly applies continuity correction", {
  expect_equal(haldane_anscombe(0, 10), 0.5 / 11)
  expect_equal(haldane_anscombe(5, 10), 5.5 / 11)
})

test_that("gam_deforce returns de-forced series", {
  set.seed(1)
  df <- tibble::tibble(year = 1980:2024,
                        e2_cdays = (1980:2024 - 1980) * 5 + rnorm(45, sd = 10))
  out <- gam_deforce(df, k = 8, early_period = c(1982, 2000))
  expect_true("e2_deforced" %in% names(out))
  expect_equal(nrow(out), nrow(df))
  # De-forced mean across early period should approximate early-period mean
  early_def_mean <- mean(out$e2_deforced[out$year >= 1982 & out$year <= 2000])
  early_obs_mean <- mean(out$e2_cdays[out$year >= 1982 & out$year <= 2000])
  expect_equal(early_def_mean, early_obs_mean, tolerance = 5)
})

test_that("pr_far_e2_one returns PR > 1 when factual exceeds counterfactual", {
  df <- tibble::tibble(year = 2014:2024,
                        e2_cdays = c(100, 150, 200, 180, 220, 250, 300, 200, 180, 220, 240),
                        e2_deforced = c(50, 60, 70, 65, 75, 80, 90, 70, 60, 75, 80))
  res <- pr_far_e2_one(df, threshold = 100, factual_period = c(2014, 2024))
  expect_true(res$pr > 1)
  expect_true(res$far > 0)
})
```

- [ ] **Step 2.3: Run tests + commit**

```bash
R --no-save -e 'testthat::test_file("tests/testthat/test-event-attribution.R")'
git add R/04_event_attribution.R tests/testthat/test-event-attribution.R
git commit -m "feat: add event attribution (GAM de-forcing + bootstrap PR/FAR + threshold grid)"
```

---

## Task 3: Wire into `_targets.R` + run

- [ ] **Step 3.1: Add to packages and source**

In `tar_option_set` packages add `"mgcv"`. In source block add:
```r
source("R/04_event_attribution.R")
```

- [ ] **Step 3.2: Add targets before `session_info`**

```r
  # --- Event Attribution -------------------------------------------------
  tar_target(
    event_attribution,
    run_event_attribution_all(
      mhw_events_list,
      gam_k = parameters$event_attribution$gam_k,
      gam_method = parameters$event_attribution$gam_method,
      e2_threshold_main = parameters$event_attribution$e2_threshold_main,
      e2_threshold_grid = parameters$event_attribution$e2_threshold_grid,
      n_boot = parameters$event_attribution$bootstrap_n,
      factual_period = parameters$event_attribution$factual_period,
      early_period = parameters$event_attribution$early_period
    )
  ),
  tar_target(
    event_attribution_csvs,
    write_event_attribution(event_attribution,
                             list(main = here::here("outputs", "tables", "event_attribution_main.csv"),
                                  grid = here::here("outputs", "tables", "event_attribution_grid.csv"),
                                  deforced = here::here("outputs", "tables", "event_attribution_deforced.csv")))
  ),

  # --- Numbers manifest (Phase 5) ----------------------------------------
  tar_target(
    numbers_phase5,
    {
      updates <- list()
      for (i in seq_len(nrow(event_attribution$main))) {
        r <- event_attribution$main[i, ]
        prefix <- sprintf("event_attribution.%s.e2_%d", r$series_id, r$threshold)
        updates[[paste0(prefix, ".pr")]] <- r$pr
        updates[[paste0(prefix, ".far")]] <- r$far
        updates[[paste0(prefix, ".pr_ci_lower")]] <- r$pr_ci_lower
        updates[[paste0(prefix, ".pr_ci_upper")]] <- r$pr_ci_upper
      }
      # Headline: SD22 bottom at E2=150
      hl <- event_attribution$main |>
        dplyr::filter(.data$series_id == "sd22_bottom",
                      .data$threshold == 150)
      if (nrow(hl) > 0L) {
        updates[["event_attribution.headline.pr"]] <- hl$pr
        updates[["event_attribution.headline.far"]] <- hl$far
      }
      update_numbers(updates)
    },
    format = "file"
  ),

  # --- Event attribution report ------------------------------------------
  tar_target(event_attribution_report, {
    source(here::here("R", "render_event_attribution_report.R"))
    render_event_attribution_report(event_attribution,
                                     here::here("outputs", "reports", "event_attribution_report.md"))
  }, format = "file"),
```

- [ ] **Step 3.3: Write report renderer `R/render_event_attribution_report.R`**

```r
library(tidyverse)
library(here)

render_event_attribution_report <- function(ea_result, out_path) {
  lines <- c(
    "# Event Attribution Report",
    "",
    sprintf("**Generated:** %s", format(Sys.time(), "%Y-%m-%d %H:%M:%S %Z")),
    "",
    "Method: GAM with smooth s(year, k=8), REML; de-forced residuals + early-period",
    "(1982–2000) mean as counterfactual; bootstrap (n=5000) PR/FAR with",
    "Haldane-Anscombe continuity correction; factual period 2014–2024.",
    "",
    "## 1. Headline: PR + FAR at E2 = 150 °C-days",
    "",
    "| Series | x factual | x counterfactual | PR | 95% PR CI | FAR | 95% FAR CI |",
    "|---|---|---|---|---|---|---|"
  )
  for (i in seq_len(nrow(ea_result$main))) {
    r <- ea_result$main[i, ]
    lines <- c(lines, sprintf("| %s | %d | %d | %.2f | [%.2f, %.2f] | %.3f | [%.3f, %.3f] |",
                              r$series_id, as.integer(r$x_factual),
                              as.integer(r$x_counterfactual),
                              r$pr, r$pr_ci_lower, r$pr_ci_upper,
                              r$far, r$far_ci_lower, r$far_ci_upper))
  }

  lines <- c(lines, "",
             "## 2. Threshold sensitivity (E2 = 60 to 200 °C-days, step 10)",
             "",
             "Per series: how PR + FAR vary across thresholds.",
             "")

  by_series <- split(ea_result$grid, ea_result$grid$series_id)
  for (sid in names(by_series)) {
    g <- by_series[[sid]]
    lines <- c(lines, sprintf("### %s", sid), "",
               "| Threshold | PR | FAR |", "|---|---|---|")
    for (i in seq_len(nrow(g))) {
      lines <- c(lines, sprintf("| %d | %.2f | %.3f |",
                                as.integer(g$threshold[i]), g$pr[i], g$far[i]))
    }
    lines <- c(lines, "")
  }

  dir.create(dirname(out_path), recursive = TRUE, showWarnings = FALSE)
  writeLines(lines, out_path)
  out_path
}
```

- [ ] **Step 3.4: Run pipeline**

```bash
R --no-save -e 'targets::tar_make()'
```

Expected runtime: 2–10 min (GAM × 4 + bootstrap n=5000 × 4 series + threshold-grid bootstrap × 15 thresholds × 4 series).

- [ ] **Step 3.5: Sanity check vs outline**

```bash
R --no-save -e '
nums <- jsonlite::read_json("outputs/numbers.json", simplifyVector = TRUE)
cat("Headline (SD22 bottom, E2=150 °C-days):\n")
cat("  PR :", nums$event_attribution.headline.pr,  " (outline: PR >> 10)\n")
cat("  FAR:", nums$event_attribution.headline.far, " (outline: FAR > 0.97)\n")
'
```

- [ ] **Step 3.6: Commit + tag**

```bash
git add R/04_event_attribution.R R/render_event_attribution_report.R _targets.R outputs/
git commit -m "feat: build event attribution + report"

R --no-save -e 'testthat::test_dir("tests/testthat")'

git tag -a phase-5-event-attribution-lock -m "Event attribution locked: GAM de-forcing + PR/FAR + threshold grid"
```

---

## Exit gate

- [ ] `tar_make()` runs cleanly
- [ ] `testthat::test_dir("tests/testthat")` zero failures
- [ ] All output artefacts exist
- [ ] Headline (SD22 bottom, E2=150) PR/FAR computed
- [ ] `git tag` shows `phase-5-event-attribution-lock`
