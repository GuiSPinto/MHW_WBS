# NCC Pipeline — Plan 4: Probabilistic Attribution + Record-Shattering EVA

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Quantify (a) how the temperature distribution has shifted since emergence (PR/FAR), (b) how MHW frequency, duration, and intensity have changed pre/post-ToE, and (c) how unprecedented the recent extremes are under stationary vs. non-stationary GEV (record-shattering classification).

**Architecture:** Two methodologically distinct analyses sharing a plan because both consume ToE outputs + canonical daily temperatures. Probabilistic attribution: Stott et al. (2004) PR/FAR with KS test + bootstrap CI. MHW detection: Hobday et al. (2016, 2018) hierarchical definition. EVA: GEV block maxima (annual/seasonal) + GPD POT, with non-stationary GEV (linearly time-varying location) as primary classification per spec §3.

**Tech Stack:** Existing R stack plus: `evd` (extreme value distributions), `extRemes` (non-stationary GEV), `ismev`, `heatwaveR` (Hobday MHW detection).

**Spec covered:** Phases 2.4 + 2.5 of `ncc_pipeline/docs/2026-04-24-ncc-pipeline-design.md`. Implements Methods §4.4 + §4.6 of paper outline.

**Methodological decisions (locked during brainstorm):**
- Record-shattering classification uses **non-stationary GEV** as primary; stationary as Extended Data sensitivity.

**Working directory:** `/Users/christianmollmann/Documents/Papers/Gui/final_analyses/ncc_pipeline/`

**Depends on:** `phase-3-fingerprinting-lock` git tag.

---

## File Structure (after this plan)

```
ncc_pipeline/
├── _targets.R                              ← MODIFIED: add probabilistic + MHW + EVA targets
├── R/
│   ├── 03_probabilistic.R                  ← NEW: PR/FAR + KS + bootstrap
│   ├── 03_mhw_detection.R                  ← NEW: Hobday MHW detection wrapper
│   ├── 03_mhw_attribution.R                ← NEW: pre/post-ToE comparison
│   └── 05_eva.R                            ← NEW: GEV (stationary + non-stat) + GPD + record-shattering
├── tests/testthat/
│   ├── test-probabilistic.R                ← NEW
│   ├── test-mhw-detection.R                ← NEW
│   ├── test-mhw-attribution.R              ← NEW
│   └── test-eva.R                          ← NEW
└── outputs/
    ├── tables/
    │   ├── probabilistic_attribution.csv   ← NEW: PR, FAR, KS p per series-season
    │   ├── mhw_events.csv                  ← NEW: full event catalogue per series
    │   ├── mhw_pre_post_toe.csv            ← NEW: count/duration/intensity pre vs post
    │   ├── eva_return_levels.csv           ← NEW: GEV+GPD return levels
    │   ├── eva_nonstationary.csv           ← NEW: non-stationary GEV fit + LRT vs stationary
    │   └── record_shattering_classification.csv ← NEW: per series-season-year
    └── reports/
        ├── probabilistic_report.md         ← NEW
        ├── mhw_attribution_report.md       ← NEW
        └── eva_report.md                   ← NEW
```

---

## Task 1: Add EVA + MHW packages to renv

- [ ] **Step 1.1: Install**

```bash
cd /Users/christianmollmann/Documents/Papers/Gui/final_analyses/ncc_pipeline
R --no-save -e 'renv::install(c("evd", "extRemes", "ismev", "heatwaveR"), prompt = FALSE); renv::snapshot(prompt = FALSE)'
```

- [ ] **Step 1.2: Commit**

```bash
git add renv.lock
git commit -m "chore: add EVA + heatwaveR packages to renv"
```

---

## Task 2: Probabilistic attribution (PR / FAR / KS)

**Files:**
- Create: `R/03_probabilistic.R`
- Test: `tests/testthat/test-probabilistic.R`

**Method (per Methods §4.4):** PR = P_1/P_0, FAR = 1 − 1/PR, where P_t = Pr(T > 90th percentile of baseline distribution) in period t. Reference period: 1950–1970 (P_0). Current period: 2010–2024 (P_1). Bootstrap CI from resampling daily temperatures within each period. KS test on the two empirical distributions.

- [ ] **Step 2.1: Write `R/03_probabilistic.R`**

```r
library(tidyverse)
library(lubridate)

#' Compute Probability Ratio + Fraction of Attributable Risk for one series.
#' @param df  tibble with date (Date), temp_c (double)
#' @param ref_period  numeric vector c(start_year, end_year)
#' @param current_period  numeric vector c(start_year, end_year)
#' @param threshold_pct  default 90 (90th percentile of reference distribution)
#' @param n_boot  bootstrap iterations
compute_pr_far_one <- function(df, ref_period, current_period,
                               threshold_pct = 90, n_boot = 10000,
                               seed = 20260424) {
  set.seed(seed)
  ref_t <- df$temp_c[lubridate::year(df$date) >= ref_period[1] &
                      lubridate::year(df$date) <= ref_period[2]]
  cur_t <- df$temp_c[lubridate::year(df$date) >= current_period[1] &
                      lubridate::year(df$date) <= current_period[2]]
  ref_t <- ref_t[!is.na(ref_t)]
  cur_t <- cur_t[!is.na(cur_t)]

  threshold <- stats::quantile(ref_t, probs = threshold_pct / 100, na.rm = TRUE)
  p0 <- mean(ref_t > threshold)
  p1 <- mean(cur_t > threshold)

  pr <- if (p0 > 0) p1 / p0 else NA_real_
  far <- if (!is.na(pr) && pr > 0) 1 - 1 / pr else NA_real_

  # Bootstrap PR
  pr_boot <- replicate(n_boot, {
    rb <- sample(ref_t, length(ref_t), replace = TRUE)
    cb <- sample(cur_t, length(cur_t), replace = TRUE)
    thr <- stats::quantile(rb, probs = threshold_pct / 100)
    p0b <- mean(rb > thr); p1b <- mean(cb > thr)
    if (p0b > 0) p1b / p0b else NA_real_
  })
  pr_ci <- stats::quantile(pr_boot, c(0.05, 0.95), na.rm = TRUE)

  # KS test
  ks <- suppressWarnings(stats::ks.test(ref_t, cur_t))

  list(
    threshold = unname(threshold),
    p0 = p0, p1 = p1, pr = pr, far = far,
    pr_ci_lower = unname(pr_ci[1]), pr_ci_upper = unname(pr_ci[2]),
    ks_statistic = unname(ks$statistic), ks_pvalue = ks$p.value,
    n_ref = length(ref_t), n_cur = length(cur_t)
  )
}

#' Run PR/FAR for all 4 series.
run_probabilistic_all <- function(series_data, ref_period, current_period,
                                   threshold_pct = 90, n_boot = 10000) {
  purrr::imap_dfr(series_data, function(df, sid) {
    res <- compute_pr_far_one(df, ref_period, current_period, threshold_pct, n_boot)
    tibble::tibble(
      series_id = sid,
      threshold = res$threshold, p0 = res$p0, p1 = res$p1,
      pr = res$pr, pr_ci_lower = res$pr_ci_lower, pr_ci_upper = res$pr_ci_upper,
      far = res$far,
      ks_statistic = res$ks_statistic, ks_pvalue = res$ks_pvalue,
      n_ref = res$n_ref, n_cur = res$n_cur
    )
  })
}

write_probabilistic <- function(df, out_path) {
  dir.create(dirname(out_path), recursive = TRUE, showWarnings = FALSE)
  readr::write_csv(df, out_path)
  out_path
}
```

- [ ] **Step 2.2: Write tests**

```r
library(testthat)
library(here)
source(here("R", "03_probabilistic.R"))

test_that("compute_pr_far_one returns PR > 1 for warmer current period", {
  set.seed(1)
  ref <- tibble::tibble(date = seq(as.Date("1950-01-01"),
                                    as.Date("1970-12-31"), by = "day"),
                        temp_c = rnorm(7670, mean = 5, sd = 1))
  cur <- tibble::tibble(date = seq(as.Date("2010-01-01"),
                                    as.Date("2024-12-31"), by = "day"),
                        temp_c = rnorm(5479, mean = 7, sd = 1))
  df <- dplyr::bind_rows(ref, cur)
  res <- compute_pr_far_one(df, c(1950, 1970), c(2010, 2024), n_boot = 100)
  expect_true(res$pr > 1)
  expect_true(res$far > 0)
  expect_true(res$ks_pvalue < 0.05)
})

test_that("PR ≈ 1 for identical reference and current distributions", {
  set.seed(2)
  ref <- tibble::tibble(date = seq(as.Date("1950-01-01"),
                                    as.Date("1970-12-31"), by = "day"),
                        temp_c = rnorm(7670, mean = 5, sd = 1))
  cur <- tibble::tibble(date = seq(as.Date("2010-01-01"),
                                    as.Date("2024-12-31"), by = "day"),
                        temp_c = rnorm(5479, mean = 5, sd = 1))
  df <- dplyr::bind_rows(ref, cur)
  res <- compute_pr_far_one(df, c(1950, 1970), c(2010, 2024), n_boot = 100)
  expect_equal(res$pr, 1, tolerance = 0.5)
})
```

- [ ] **Step 2.3: Run tests + commit**

```bash
R --no-save -e 'testthat::test_file("tests/testthat/test-probabilistic.R")'
git add R/03_probabilistic.R tests/testthat/test-probabilistic.R
git commit -m "feat: add PR/FAR probabilistic attribution"
```

---

## Task 3: MHW detection (Hobday wrapper)

**Files:**
- Create: `R/03_mhw_detection.R`
- Test: `tests/testthat/test-mhw-detection.R`

- [ ] **Step 3.1: Write `R/03_mhw_detection.R`**

```r
library(tidyverse)
library(lubridate)
library(heatwaveR)

#' Detect MHW events using Hobday et al. (2016, 2018) hierarchical definition.
#' Wraps heatwaveR::ts2clm + heatwaveR::detect_event.
#' @param df  tibble with date (Date), temp_c (double)
#' @param climatology_period  c(start_year, end_year) — used as climatology base
#' @param threshold_pct  default 90 (90th percentile)
detect_mhw_events <- function(df, climatology_period, threshold_pct = 90,
                              min_duration_days = 5, climatology_window_days = 11) {
  # heatwaveR expects columns t (Date) and temp (numeric)
  d <- df |> dplyr::transmute(t = .data$date, temp = .data$temp_c) |>
    dplyr::arrange(.data$t)
  clm <- heatwaveR::ts2clm(
    d,
    climatologyPeriod = c(sprintf("%d-01-01", climatology_period[1]),
                          sprintf("%d-12-31", climatology_period[2])),
    pctile = threshold_pct,
    windowHalfWidth = floor(climatology_window_days / 2)
  )
  ev <- heatwaveR::detect_event(clm, minDuration = min_duration_days)
  ev$event |> tibble::as_tibble()
}

write_mhw_events <- function(events_per_series, out_path) {
  out <- dplyr::bind_rows(events_per_series, .id = "series_id")
  dir.create(dirname(out_path), recursive = TRUE, showWarnings = FALSE)
  readr::write_csv(out, out_path)
  out_path
}
```

- [ ] **Step 3.2: Write tests**

```r
library(testthat)
library(here)
source(here("R", "03_mhw_detection.R"))

test_that("detect_mhw_events identifies events in synthetic warm spike", {
  base_dates <- seq(as.Date("1980-01-01"), as.Date("2010-12-31"), by = "day")
  base_temp  <- 10 + 5 * sin(2 * pi * lubridate::yday(base_dates) / 365.25) +
                stats::rnorm(length(base_dates), sd = 0.5)
  # Insert a 10-day warm spike in 2005
  spike_idx <- which(base_dates >= as.Date("2005-07-01") &
                     base_dates <= as.Date("2005-07-10"))
  base_temp[spike_idx] <- base_temp[spike_idx] + 5
  df <- tibble::tibble(date = base_dates, temp_c = base_temp)
  events <- detect_mhw_events(df, climatology_period = c(1980, 2010))
  expect_true(nrow(events) > 0)
  # Some event should overlap July 2005
  expect_true(any(events$date_start <= as.Date("2005-07-10") &
                  events$date_end   >= as.Date("2005-07-01")))
})
```

- [ ] **Step 3.3: Run tests + commit**

```bash
R --no-save -e 'testthat::test_file("tests/testthat/test-mhw-detection.R")'
git add R/03_mhw_detection.R tests/testthat/test-mhw-detection.R
git commit -m "feat: add Hobday MHW detection via heatwaveR"
```

---

## Task 4: MHW attribution (pre/post-ToE comparison)

**Files:**
- Create: `R/03_mhw_attribution.R`
- Test: `tests/testthat/test-mhw-attribution.R`

- [ ] **Step 4.1: Write `R/03_mhw_attribution.R`**

```r
library(tidyverse)
library(lubridate)

#' Compare MHW characteristics pre vs post-ToE for one series.
#' Uses median ToE across the 4 seasons of that series.
mhw_pre_post_toe <- function(events, toe_year_per_series) {
  if (nrow(events) == 0L) return(tibble::tibble())
  events <- events |>
    dplyr::mutate(year = lubridate::year(.data$date_start),
                  period = ifelse(.data$year < toe_year_per_series, "pre", "post"))

  # Per-period summary: count, mean duration, mean intensity, mean cum intensity
  events |>
    dplyr::group_by(.data$period) |>
    dplyr::summarise(
      n_events = dplyr::n(),
      mean_duration_days = mean(.data$duration, na.rm = TRUE),
      max_duration_days = max(.data$duration, na.rm = TRUE),
      mean_intensity_max = mean(.data$intensity_max, na.rm = TRUE),
      mean_intensity_mean = mean(.data$intensity_mean, na.rm = TRUE),
      mean_intensity_cumulative = mean(.data$intensity_cumulative, na.rm = TRUE),
      .groups = "drop"
    )
}

#' Compute MHW-based FAR using pre/post-ToE periods.
#' Risk ratio = (events_post / years_post) / (events_pre / years_pre).
compute_mhw_far <- function(pre_post_summary, n_years_pre, n_years_post) {
  pre  <- pre_post_summary |> dplyr::filter(.data$period == "pre")
  post <- pre_post_summary |> dplyr::filter(.data$period == "post")
  if (nrow(pre) == 0 || nrow(post) == 0) {
    return(list(rr = NA_real_, far = NA_real_))
  }
  rate_pre  <- pre$n_events / n_years_pre
  rate_post <- post$n_events / n_years_post
  rr <- rate_post / rate_pre
  list(
    rr = rr,
    far = if (!is.na(rr) && rr > 0) 1 - 1 / rr else NA_real_,
    n_events_pre = pre$n_events,
    n_events_post = post$n_events,
    rate_pre = rate_pre,
    rate_post = rate_post
  )
}

#' Run MHW attribution for all 4 series given events tables and ToE per series.
run_mhw_attribution_all <- function(events_per_series, toe_table,
                                     n_years_pre = 56L, n_years_post = 19L) {
  toe_by_series <- toe_table |>
    dplyr::group_by(.data$series_id) |>
    dplyr::summarise(toe_year = stats::median(.data$toe_year, na.rm = TRUE),
                     .groups = "drop")

  purrr::imap_dfr(events_per_series, function(events, sid) {
    toe_y <- toe_by_series$toe_year[toe_by_series$series_id == sid]
    if (length(toe_y) == 0 || is.na(toe_y)) return(tibble::tibble(series_id = sid))
    summ <- mhw_pre_post_toe(events, toe_y)
    far <- compute_mhw_far(summ, n_years_pre = toe_y - 1950 + 1,
                                n_years_post = 2024 - toe_y + 1)
    tibble::tibble(
      series_id = sid,
      toe_year = toe_y,
      n_events_pre = far$n_events_pre %||% NA_integer_,
      n_events_post = far$n_events_post %||% NA_integer_,
      rate_pre_per_year = far$rate_pre %||% NA_real_,
      rate_post_per_year = far$rate_post %||% NA_real_,
      risk_ratio = far$rr %||% NA_real_,
      far = far$far %||% NA_real_,
      mean_duration_pre = summ$mean_duration_days[summ$period == "pre"] %||% NA_real_,
      mean_duration_post = summ$mean_duration_days[summ$period == "post"] %||% NA_real_,
      duration_change_pct = if (length(summ$mean_duration_days[summ$period == "pre"]) > 0)
        100 * (summ$mean_duration_days[summ$period == "post"] /
               summ$mean_duration_days[summ$period == "pre"] - 1) else NA_real_,
      mean_intensity_pre = summ$mean_intensity_mean[summ$period == "pre"] %||% NA_real_,
      mean_intensity_post = summ$mean_intensity_mean[summ$period == "post"] %||% NA_real_,
      mean_cumulative_intensity_pre = summ$mean_intensity_cumulative[summ$period == "pre"] %||% NA_real_,
      mean_cumulative_intensity_post = summ$mean_intensity_cumulative[summ$period == "post"] %||% NA_real_
    )
  })
}

`%||%` <- function(a, b) if (is.null(a) || length(a) == 0) b else a
```

- [ ] **Step 4.2: Write tests**

```r
library(testthat)
library(here)
source(here("R", "03_mhw_attribution.R"))

test_that("compute_mhw_far returns RR > 1 when post period has more events", {
  pre_post <- tibble::tibble(
    period = c("pre", "post"),
    n_events = c(5, 20)
  )
  res <- compute_mhw_far(pre_post, n_years_pre = 50, n_years_post = 20)
  expect_true(res$rr > 1)
  expect_true(res$far > 0)
})

test_that("mhw_pre_post_toe partitions events correctly by year", {
  events <- tibble::tibble(
    date_start = as.Date(c("1990-01-01", "2010-01-01", "2015-01-01")),
    date_end   = as.Date(c("1990-01-10", "2010-01-15", "2015-01-20")),
    duration = c(10, 15, 20),
    intensity_max = c(2, 3, 4),
    intensity_mean = c(1.5, 2.5, 3.5),
    intensity_cumulative = c(15, 37.5, 70)
  )
  out <- mhw_pre_post_toe(events, toe_year_per_series = 2005)
  expect_equal(out$n_events[out$period == "pre"], 1L)
  expect_equal(out$n_events[out$period == "post"], 2L)
})
```

- [ ] **Step 4.3: Run tests + commit**

```bash
R --no-save -e 'testthat::test_file("tests/testthat/test-mhw-attribution.R")'
git add R/03_mhw_attribution.R tests/testthat/test-mhw-attribution.R
git commit -m "feat: add MHW pre/post-ToE attribution"
```

---

## Task 5: Extreme Value Analysis (GEV + GPD + non-stationary + record-shattering)

**Files:**
- Create: `R/05_eva.R`
- Test: `tests/testthat/test-eva.R`

- [ ] **Step 5.1: Write `R/05_eva.R`**

```r
library(tidyverse)
library(lubridate)
library(extRemes)

#' Stationary GEV fit on annual maxima.
fit_gev_stationary <- function(annual_max_values, return_periods = c(10, 50, 100, 500, 1000)) {
  vals <- annual_max_values[is.finite(annual_max_values)]
  if (length(vals) < 15L) return(NULL)
  fit <- extRemes::fevd(vals, type = "GEV")
  rl <- extRemes::return.level(fit, return.period = return_periods)
  tibble::tibble(
    return_period = return_periods,
    return_level = as.numeric(rl)
  )
}

#' Non-stationary GEV: location varies linearly with year.
#' Returns fit + LRT vs stationary.
fit_gev_nonstationary <- function(years, annual_max_values) {
  ok <- is.finite(annual_max_values)
  yr <- years[ok]; v <- annual_max_values[ok]
  if (length(v) < 15L) return(list(fit = NULL, p_lrt = NA_real_,
                                    mu_intercept = NA, mu_slope = NA))
  yr_centred <- yr - mean(yr)
  fit_s  <- extRemes::fevd(v, type = "GEV")
  fit_ns <- extRemes::fevd(v, type = "GEV",
                            location.fun = ~ yr_centred,
                            data = data.frame(yr_centred = yr_centred))
  lrt <- extRemes::lr.test(fit_s, fit_ns)
  list(
    fit_stat = fit_s, fit_ns = fit_ns,
    p_lrt = as.numeric(lrt$p.value),
    mu_intercept = unname(fit_ns$results$par["mu0"]),
    mu_slope = unname(fit_ns$results$par["mu1"]),
    aic_stat = -2 * fit_s$results$value + 2 * length(fit_s$results$par),
    aic_ns   = -2 * fit_ns$results$value + 2 * length(fit_ns$results$par)
  )
}

#' Annual maxima of seasonal anomalies (one value per (series-season-year)).
#' Anomaly = daily T - climatology DOY mean (computed over baseline_period).
seasonal_anomaly_max <- function(df, season, baseline_period) {
  stopifnot(all(c("date", "temp_c") %in% names(df)))
  doy_clim <- df |>
    dplyr::filter(lubridate::year(.data$date) >= baseline_period[1],
                   lubridate::year(.data$date) <= baseline_period[2]) |>
    dplyr::mutate(doy = lubridate::yday(.data$date)) |>
    dplyr::group_by(.data$doy) |>
    dplyr::summarise(clim = mean(.data$temp_c, na.rm = TRUE), .groups = "drop")

  df_an <- df |>
    dplyr::mutate(doy = lubridate::yday(.data$date),
                  month = lubridate::month(.data$date),
                  season_id = dplyr::case_when(
                    .data$month %in% c(12, 1, 2) ~ "DJF",
                    .data$month %in% c(3, 4, 5)  ~ "MAM",
                    .data$month %in% c(6, 7, 8)  ~ "JJA",
                    .data$month %in% c(9, 10, 11) ~ "SON"
                  ),
                  season_year = ifelse(.data$month == 12L,
                                        lubridate::year(.data$date) + 1L,
                                        lubridate::year(.data$date))) |>
    dplyr::left_join(doy_clim, by = "doy") |>
    dplyr::mutate(anom = .data$temp_c - .data$clim) |>
    dplyr::filter(.data$season_id == !!season)

  df_an |>
    dplyr::group_by(.data$season_year) |>
    dplyr::summarise(annual_max_anom = max(.data$anom, na.rm = TRUE),
                     .groups = "drop") |>
    dplyr::filter(is.finite(.data$annual_max_anom))
}

#' Classify each season-year as Normal / Record-breaking / Record-shattering.
#' Normal: max < 10-yr return level
#' Record-breaking: max exceeds running max-so-far
#' Record-shattering: return period under (non-)stationary GEV >= 1000 years
classify_record_shattering <- function(maxima_df, gev_classification = "non_stationary",
                                        rs_return_period = 1000) {
  if (nrow(maxima_df) < 15L) return(tibble::tibble())
  maxima_df <- maxima_df |> dplyr::arrange(.data$season_year)

  # Stationary GEV for return-level reference
  fit_s <- extRemes::fevd(maxima_df$annual_max_anom, type = "GEV")
  rl_10   <- as.numeric(extRemes::return.level(fit_s, return.period = 10))
  rl_1000 <- as.numeric(extRemes::return.level(fit_s, return.period = rs_return_period))

  if (gev_classification == "non_stationary") {
    yr_c <- maxima_df$season_year - mean(maxima_df$season_year)
    fit_ns <- tryCatch(
      extRemes::fevd(maxima_df$annual_max_anom, type = "GEV",
                      location.fun = ~ yr_c,
                      data = data.frame(yr_c = yr_c)),
      error = function(e) NULL
    )
    if (!is.null(fit_ns)) {
      rl_1000_ns <- vapply(seq_len(nrow(maxima_df)), function(i) {
        as.numeric(extRemes::return.level(fit_ns, return.period = rs_return_period))[i]
      }, numeric(1))
    } else {
      rl_1000_ns <- rep(rl_1000, nrow(maxima_df))
    }
  } else {
    rl_1000_ns <- rep(rl_1000, nrow(maxima_df))
  }

  running_max <- cummax(maxima_df$annual_max_anom)
  prev_max <- c(-Inf, running_max[-length(running_max)])
  is_breaking <- maxima_df$annual_max_anom > prev_max
  is_shattering <- maxima_df$annual_max_anom > rl_1000_ns

  classification <- dplyr::case_when(
    is_shattering ~ "record_shattering",
    is_breaking   ~ "record_breaking",
    maxima_df$annual_max_anom < rl_10 ~ "normal",
    TRUE          ~ "elevated"
  )

  tibble::tibble(
    season_year = maxima_df$season_year,
    annual_max_anom = maxima_df$annual_max_anom,
    rl_10 = rl_10,
    rl_1000_ns = rl_1000_ns,
    is_breaking = is_breaking,
    is_shattering = is_shattering,
    classification = classification
  )
}

#' Run EVA + classification for every (series × season).
run_eva_all <- function(series_data, baseline_period,
                        return_periods = c(10, 50, 100, 500, 1000),
                        rs_classification = "non_stationary") {
  combos <- expand.grid(series_id = names(series_data),
                        season = c("DJF", "MAM", "JJA", "SON"),
                        stringsAsFactors = FALSE)
  out_rl <- list()
  out_class <- list()
  out_ns <- list()
  for (i in seq_len(nrow(combos))) {
    sid <- combos$series_id[i]; ssn <- combos$season[i]
    maxima <- seasonal_anomaly_max(series_data[[sid]], ssn, baseline_period)
    if (nrow(maxima) < 15L) next

    rl <- fit_gev_stationary(maxima$annual_max_anom, return_periods)
    if (!is.null(rl)) {
      rl$series_id <- sid; rl$season <- ssn
      out_rl[[length(out_rl) + 1L]] <- rl
    }

    ns <- fit_gev_nonstationary(maxima$season_year, maxima$annual_max_anom)
    out_ns[[length(out_ns) + 1L]] <- tibble::tibble(
      series_id = sid, season = ssn,
      mu_intercept = ns$mu_intercept, mu_slope = ns$mu_slope,
      aic_stationary = ns$aic_stat, aic_ns = ns$aic_ns,
      p_lrt = ns$p_lrt
    )

    cl <- classify_record_shattering(maxima, gev_classification = rs_classification)
    if (nrow(cl) > 0L) {
      cl$series_id <- sid; cl$season <- ssn
      out_class[[length(out_class) + 1L]] <- cl
    }
  }
  list(
    return_levels = dplyr::bind_rows(out_rl),
    nonstationary = dplyr::bind_rows(out_ns),
    classification = dplyr::bind_rows(out_class)
  )
}

write_eva_outputs <- function(eva_result, paths) {
  for (p in paths) dir.create(dirname(p), recursive = TRUE, showWarnings = FALSE)
  readr::write_csv(eva_result$return_levels, paths$return_levels)
  readr::write_csv(eva_result$nonstationary, paths$nonstationary)
  readr::write_csv(eva_result$classification, paths$classification)
  paths
}
```

- [ ] **Step 5.2: Write tests**

```r
library(testthat)
library(here)
source(here("R", "05_eva.R"))

test_that("fit_gev_stationary returns return-level table for synthetic GEV", {
  set.seed(1)
  vals <- evd::rgev(40, loc = 0, scale = 1, shape = 0)
  rl <- fit_gev_stationary(vals)
  expect_true(nrow(rl) > 0)
  expect_true(all(rl$return_period %in% c(10, 50, 100, 500, 1000)))
  # 1000-yr return level should be larger than 10-yr
  expect_true(rl$return_level[rl$return_period == 1000] >
              rl$return_level[rl$return_period == 10])
})

test_that("fit_gev_nonstationary detects upward trend", {
  set.seed(2)
  yrs <- 1950:2024
  vals <- (yrs - 1950) * 0.05 + evd::rgev(75, loc = 0, scale = 1, shape = 0)
  res <- fit_gev_nonstationary(yrs, vals)
  expect_true(is.finite(res$mu_slope))
  expect_true(res$mu_slope > 0)
})

test_that("classify_record_shattering returns valid categories", {
  set.seed(3)
  d <- tibble::tibble(
    season_year = 1950:2024,
    annual_max_anom = (1950:2024 - 1950) * 0.05 + rnorm(75, sd = 0.5)
  )
  cl <- classify_record_shattering(d)
  expect_true(all(cl$classification %in%
                  c("normal", "elevated", "record_breaking", "record_shattering")))
})
```

- [ ] **Step 5.3: Run tests + commit**

```bash
R --no-save -e 'testthat::test_file("tests/testthat/test-eva.R")'
git add R/05_eva.R tests/testthat/test-eva.R
git commit -m "feat: add EVA (GEV stationary + non-stationary) + record-shattering classification"
```

---

## Task 6: Wire into `_targets.R`

- [ ] **Step 6.1: Add packages and source**

In `tar_option_set(packages = c(...))` add `"heatwaveR"`, `"extRemes"`, `"evd"`. In source block add:
```r
source("R/03_probabilistic.R")
source("R/03_mhw_detection.R")
source("R/03_mhw_attribution.R")
source("R/05_eva.R")
```

- [ ] **Step 6.2: Append targets before `session_info`**

```r
  # --- Probabilistic attribution -----------------------------------------
  tar_target(series_data_list,
             list(sd22_surface = sd22_surface, sd22_bottom = sd22_bottom,
                  sd24_surface = sd24_surface, sd24_bottom = sd24_bottom)),
  tar_target(
    probabilistic_attribution,
    run_probabilistic_all(series_data_list,
                          ref_period = parameters$probabilistic$ref_period,
                          current_period = parameters$probabilistic$current_period,
                          threshold_pct = parameters$mhw$threshold_pct,
                          n_boot = parameters$probabilistic$bootstrap_n)
  ),
  tar_target(
    probabilistic_csv,
    write_probabilistic(probabilistic_attribution,
                        here::here("outputs", "tables", "probabilistic_attribution.csv")),
    format = "file"
  ),

  # --- MHW detection (Hobday) --------------------------------------------
  tar_target(
    mhw_events_list,
    purrr::map(series_data_list, function(df) {
      detect_mhw_events(df,
                        climatology_period = parameters$mhw$reference_period,
                        threshold_pct = parameters$mhw$threshold_pct,
                        min_duration_days = parameters$mhw$min_duration_days,
                        climatology_window_days = parameters$mhw$climatology_window_days)
    })
  ),
  tar_target(
    mhw_events_csv,
    write_mhw_events(mhw_events_list,
                      here::here("outputs", "tables", "mhw_events.csv")),
    format = "file"
  ),

  # --- MHW attribution pre/post-ToE --------------------------------------
  tar_target(
    mhw_attribution,
    run_mhw_attribution_all(mhw_events_list, toe_primary)
  ),
  tar_target(
    mhw_attribution_csv,
    {
      readr::write_csv(mhw_attribution, here::here("outputs", "tables", "mhw_pre_post_toe.csv"))
      here::here("outputs", "tables", "mhw_pre_post_toe.csv")
    },
    format = "file"
  ),

  # --- EVA + record-shattering -------------------------------------------
  tar_target(
    eva_result,
    run_eva_all(series_data_list,
                baseline_period = parameters$baselines$primary,
                return_periods = parameters$eva$return_periods,
                rs_classification = parameters$eva$classification)
  ),
  tar_target(
    eva_csvs,
    write_eva_outputs(eva_result,
                      list(return_levels = here::here("outputs", "tables", "eva_return_levels.csv"),
                           nonstationary = here::here("outputs", "tables", "eva_nonstationary.csv"),
                           classification = here::here("outputs", "tables", "record_shattering_classification.csv")))
  ),

  # --- Numbers manifest (Phase 4) ----------------------------------------
  tar_target(
    numbers_phase4,
    {
      updates <- list()
      for (i in seq_len(nrow(probabilistic_attribution))) {
        r <- probabilistic_attribution[i, ]
        prefix <- sprintf("probabilistic.%s", r$series_id)
        updates[[paste0(prefix, ".pr")]] <- r$pr
        updates[[paste0(prefix, ".far")]] <- r$far
        updates[[paste0(prefix, ".pr_ci_lower")]] <- r$pr_ci_lower
        updates[[paste0(prefix, ".pr_ci_upper")]] <- r$pr_ci_upper
        updates[[paste0(prefix, ".ks_p")]] <- r$ks_pvalue
      }
      updates[["probabilistic.pr.range_min"]] <- min(probabilistic_attribution$pr, na.rm = TRUE)
      updates[["probabilistic.pr.range_max"]] <- max(probabilistic_attribution$pr, na.rm = TRUE)
      updates[["probabilistic.far.range_min"]] <- min(probabilistic_attribution$far, na.rm = TRUE)
      updates[["probabilistic.far.range_max"]] <- max(probabilistic_attribution$far, na.rm = TRUE)
      for (i in seq_len(nrow(mhw_attribution))) {
        r <- mhw_attribution[i, ]
        prefix <- sprintf("mhw.%s", r$series_id)
        updates[[paste0(prefix, ".risk_ratio")]] <- r$risk_ratio
        updates[[paste0(prefix, ".far")]] <- r$far
        updates[[paste0(prefix, ".duration_change_pct")]] <- r$duration_change_pct
      }
      n_shatter <- eva_result$classification |>
        dplyr::filter(.data$is_shattering) |>
        dplyr::group_by(.data$series_id, .data$season) |>
        dplyr::summarise(n = dplyr::n(), .groups = "drop")
      for (i in seq_len(nrow(n_shatter))) {
        updates[[sprintf("eva.record_shattering.%s.%s.n",
                          n_shatter$series_id[i], tolower(n_shatter$season[i]))]] <- n_shatter$n[i]
      }
      updates[["eva.record_shattering.total"]] <- sum(eva_result$classification$is_shattering)
      update_numbers(updates)
    },
    format = "file"
  ),
```

- [ ] **Step 6.3: Run pipeline**

```bash
R --no-save -e 'targets::tar_make()'
```

Expected runtime: 5–15 min (10000-replicate bootstrap × 4 series for probabilistic; MHW detection × 4; EVA × 16).

- [ ] **Step 6.4: Sanity check**

```bash
R --no-save -e '
nums <- jsonlite::read_json("outputs/numbers.json", simplifyVector = TRUE)
cat("Probabilistic (outline: PR 7.7-9.8, FAR 0.87-0.90):\n")
cat("  PR :", round(nums$probabilistic.pr.range_min,2), "-", round(nums$probabilistic.pr.range_max,2), "\n")
cat("  FAR:", round(nums$probabilistic.far.range_min,2), "-", round(nums$probabilistic.far.range_max,2), "\n\n")
cat("MHW attribution (outline: RR 1.14-1.56, FAR 0.12-0.36, dur change +86 to +233%):\n")
mhw <- read.csv("outputs/tables/mhw_pre_post_toe.csv")
print(mhw[, c("series_id","risk_ratio","far","duration_change_pct")])
cat("\nRecord-shattering (outline: 0-16 per series-season):\n")
cat("  Total events:", nums$eva.record_shattering.total, "\n")
'
```

- [ ] **Step 6.5: Commit**

```bash
git add _targets.R outputs/
git commit -m "feat: build probabilistic attribution + MHW attribution + EVA"
```

---

## Task 7: Render reports

**Files:**
- Create: `R/render_probabilistic_report.R`
- Create: `R/render_mhw_attribution_report.R`
- Create: `R/render_eva_report.R`
- Modify: `_targets.R`

- [ ] **Step 7.1: Write `R/render_probabilistic_report.R`**

```r
library(tidyverse)
library(here)

render_probabilistic_report <- function(prob_df, out_path) {
  lines <- c(
    "# Probabilistic Attribution Report",
    "",
    sprintf("**Generated:** %s", format(Sys.time(), "%Y-%m-%d %H:%M:%S %Z")),
    "",
    "## PR / FAR per series (90th percentile of 1950–1970 baseline)",
    "Reference: 1950–1970, current: 2010–2024.",
    "",
    "| Series | Threshold (°C) | P0 | P1 | PR | 90% PR CI | FAR | KS p |",
    "|---|---|---|---|---|---|---|---|"
  )
  for (i in seq_len(nrow(prob_df))) {
    r <- prob_df[i, ]
    lines <- c(lines, sprintf("| %s | %.2f | %.4f | %.4f | %.2f | [%.2f, %.2f] | %.3f | %.2e |",
                              r$series_id, r$threshold,
                              r$p0, r$p1, r$pr,
                              r$pr_ci_lower, r$pr_ci_upper,
                              r$far, r$ks_pvalue))
  }
  dir.create(dirname(out_path), recursive = TRUE, showWarnings = FALSE)
  writeLines(lines, out_path)
  out_path
}
```

- [ ] **Step 7.2: Write `R/render_mhw_attribution_report.R`**

```r
library(tidyverse)
library(here)

render_mhw_attribution_report <- function(mhw_df, out_path) {
  lines <- c(
    "# MHW Attribution Report (pre/post-ToE)",
    "",
    sprintf("**Generated:** %s", format(Sys.time(), "%Y-%m-%d %H:%M:%S %Z")),
    "",
    "Per-series risk ratio + duration change comparing MHW events before vs after",
    "the median ToE year for that series.",
    "",
    "| Series | Median ToE | Pre events | Post events | RR | FAR | Mean dur pre (d) | Mean dur post (d) | Δ dur (%) |",
    "|---|---|---|---|---|---|---|---|---|"
  )
  for (i in seq_len(nrow(mhw_df))) {
    r <- mhw_df[i, ]
    lines <- c(lines, sprintf("| %s | %d | %s | %s | %.2f | %.2f | %.1f | %.1f | %.1f |",
                              r$series_id, as.integer(r$toe_year),
                              ifelse(is.na(r$n_events_pre), "—", as.character(r$n_events_pre)),
                              ifelse(is.na(r$n_events_post), "—", as.character(r$n_events_post)),
                              r$risk_ratio %||% NA,
                              r$far %||% NA,
                              r$mean_duration_pre %||% NA,
                              r$mean_duration_post %||% NA,
                              r$duration_change_pct %||% NA))
  }
  dir.create(dirname(out_path), recursive = TRUE, showWarnings = FALSE)
  writeLines(lines, out_path)
  out_path
}

`%||%` <- function(a, b) if (is.null(a) || (length(a) == 1 && is.na(a))) b else a
```

- [ ] **Step 7.3: Write `R/render_eva_report.R`**

```r
library(tidyverse)
library(here)

render_eva_report <- function(eva_result, out_path) {
  rl <- eva_result$return_levels
  ns <- eva_result$nonstationary
  cl <- eva_result$classification

  lines <- c(
    "# Extreme Value Analysis Report",
    "",
    sprintf("**Generated:** %s", format(Sys.time(), "%Y-%m-%d %H:%M:%S %Z")),
    "",
    "## 1. Return levels (stationary GEV, °C anomaly)",
    "",
    "| Series | Season | RP=10 | RP=100 | RP=1000 |",
    "|---|---|---|---|---|"
  )
  by_combo <- split(rl, list(rl$series_id, rl$season), drop = TRUE)
  for (gn in names(by_combo)) {
    g <- by_combo[[gn]]
    rl10  <- g$return_level[g$return_period == 10]
    rl100 <- g$return_level[g$return_period == 100]
    rl1k  <- g$return_level[g$return_period == 1000]
    sid <- g$series_id[1]; ssn <- g$season[1]
    lines <- c(lines, sprintf("| %s | %s | %.2f | %.2f | %.2f |", sid, ssn, rl10, rl100, rl1k))
  }

  lines <- c(lines, "",
             "## 2. Non-stationary GEV (location ~ year)",
             "",
             "| Series | Season | μ slope | LRT p | AIC stat | AIC ns |",
             "|---|---|---|---|---|---|")
  for (i in seq_len(nrow(ns))) {
    r <- ns[i, ]
    lines <- c(lines, sprintf("| %s | %s | %.4f | %.3f | %.1f | %.1f |",
                              r$series_id, r$season,
                              r$mu_slope %||% NA, r$p_lrt %||% NA,
                              r$aic_stationary %||% NA, r$aic_ns %||% NA))
  }

  lines <- c(lines, "",
             "## 3. Record-shattering counts (RP ≥ 1000 yr under non-stationary GEV)",
             "",
             "| Series | Season | N record-shattering | N record-breaking |",
             "|---|---|---|---|")
  by_combo2 <- split(cl, list(cl$series_id, cl$season), drop = TRUE)
  for (gn in names(by_combo2)) {
    g <- by_combo2[[gn]]
    sid <- g$series_id[1]; ssn <- g$season[1]
    lines <- c(lines, sprintf("| %s | %s | %d | %d |",
                              sid, ssn,
                              sum(g$is_shattering, na.rm = TRUE),
                              sum(g$is_breaking, na.rm = TRUE)))
  }

  dir.create(dirname(out_path), recursive = TRUE, showWarnings = FALSE)
  writeLines(lines, out_path)
  out_path
}

`%||%` <- function(a, b) if (is.null(a) || (length(a) == 1 && is.na(a))) b else a
```

- [ ] **Step 7.4: Wire into `_targets.R`**

Append before `session_info`:

```r
  tar_target(probabilistic_report, {
    source(here::here("R", "render_probabilistic_report.R"))
    render_probabilistic_report(probabilistic_attribution,
                                 here::here("outputs", "reports", "probabilistic_report.md"))
  }, format = "file"),
  tar_target(mhw_attribution_report, {
    source(here::here("R", "render_mhw_attribution_report.R"))
    render_mhw_attribution_report(mhw_attribution,
                                   here::here("outputs", "reports", "mhw_attribution_report.md"))
  }, format = "file"),
  tar_target(eva_report, {
    source(here::here("R", "render_eva_report.R"))
    render_eva_report(eva_result,
                       here::here("outputs", "reports", "eva_report.md"))
  }, format = "file"),
```

- [ ] **Step 7.5: Run + commit**

```bash
R --no-save -e 'targets::tar_make()'
git add R/render_*.R _targets.R outputs/reports/
git commit -m "feat: render probabilistic + MHW attribution + EVA reports"
```

---

## Task 8: Full tests + tag

- [ ] **Step 8.1: Run tests**

```bash
R --no-save -e 'testthat::test_dir("tests/testthat")'
```

Expected: 110+ assertions pass.

- [ ] **Step 8.2: Sanity gates**

Compare locked numbers to outline:

| Metric | Outline | Acceptable lock range |
|---|---|---|
| PR | 7.7–9.8 | 5–15 (factor-of-2 OK) |
| FAR (probabilistic) | 0.87–0.90 | 0.7–0.95 |
| MHW RR | 1.14–1.56 | 1.0–2.5 |
| MHW duration change % | +86 to +233 | +50 to +400 |
| Record-shattering total | 0–16 per series-season | 0–25 |

- [ ] **Step 8.3: Tag**

```bash
git tag -a phase-4-probabilistic-eva-lock -m "Probabilistic attribution + MHW attribution + EVA + record-shattering classification all locked"
```

---

## Exit gate

- [ ] `tar_make()` runs cleanly
- [ ] `testthat::test_dir("tests/testthat")` zero failures
- [ ] All output artefacts exist
- [ ] Locked values within sanity gates above (or divergence flagged in reports)
- [ ] Christian reviewed reports
- [ ] `git tag` shows `phase-4-probabilistic-eva-lock`

When ticked: ready for Plan 5 (Event Attribution).
