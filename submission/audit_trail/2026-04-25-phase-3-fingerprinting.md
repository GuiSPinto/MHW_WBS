# NCC Pipeline — Plan 3: Detection & Attribution via Fingerprinting

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Decompose observed warming into contributions from external climate drivers (GMST, NAO, AMO) using three independent detection-and-attribution methods. Lock the **DLM (KFAS state-space model) as headline**, with Total Least Squares (TLS) and Proxy Optimal Fingerprinting (Proxy-OF) as Extended Data sensitivities. Produce the GMST+AMO counterfactual reconstruction that quantifies attributable MHW burden.

**Architecture:** Port methodology from `consolidated_optimal_fingerprinting_temperature/optimal_fingerprinting_consolidated.r` into the canonical pipeline. Read from canonical CSVs (4 temperature series + 3 driver indices already in `data/raw/`). Produce annual + seasonal scaling factors (β for TLS, γ for DLM, OF detection statistic) per (series × driver × method). Counterfactual reconstruction subtracts driver-attributable signal from observed daily temperatures using DLM coefficients.

**Tech Stack:** Existing R stack plus: `KFAS` (state-space DLM), `zoo`, `MASS` (TLS via SVD).

**Spec covered:** Phase 2.3 of `ncc_pipeline/docs/2026-04-24-ncc-pipeline-design.md`. Implements Methods §4.3 of paper outline.

**Methodological decisions (locked during brainstorm):**
- DLM is headline; TLS demoted to Extended Data sensitivity (TLS β for AMO is implausibly large 6.5–12.4)
- Counterfactual removes BOTH GMST and AMO contributions (DLM coefficients); GMST-only retained as sensitivity

**Working directory:** `/Users/christianmollmann/Documents/Papers/Gui/final_analyses/ncc_pipeline/`

**Depends on:** `phase-2-toe-lock` git tag.

---

## File Structure (after this plan)

```
ncc_pipeline/
├── _targets.R                              ← MODIFIED: add fingerprinting + counterfactual targets
├── R/
│   ├── 02_fingerprinting.R                 ← NEW: Proxy-OF + TLS + DLM
│   ├── 02_counterfactual.R                 ← NEW: counterfactual T from DLM coeffs
│   └── annual_means.R                      ← NEW: daily → annual helper (for fingerprinting)
├── tests/testthat/
│   ├── test-annual-means.R                 ← NEW
│   ├── test-fingerprinting.R               ← NEW (synthetic-driver tests)
│   └── test-counterfactual.R               ← NEW
└── outputs/
    ├── tables/
    │   ├── annual_means.csv                ← NEW: 4 series × 75 yr (+ drivers aligned)
    │   ├── fingerprinting_dlm.csv          ← NEW: γ, CI, p per (series × driver) — HEADLINE
    │   ├── fingerprinting_tls.csv          ← NEW: β, CI per (series × driver) — sensitivity
    │   ├── fingerprinting_of.csv           ← NEW: OF detection result per series — sensitivity
    │   ├── fingerprinting_seasonal.csv     ← NEW: per (series × season × driver) with optimal lag
    │   ├── counterfactual_daily.csv        ← NEW: observed vs counterfactual T per series
    │   └── counterfactual_summary.csv      ← NEW: attributable MHW days per series
    └── reports/
        └── fingerprinting_report.md        ← NEW
```

---

## Task 1: Add KFAS to renv

- [ ] **Step 1.1: Install**

```bash
cd /Users/christianmollmann/Documents/Papers/Gui/final_analyses/ncc_pipeline
R --no-save -e 'renv::install("KFAS", prompt = FALSE); renv::snapshot(prompt = FALSE)'
```

- [ ] **Step 1.2: Commit**

```bash
git add renv.lock
git commit -m "chore: add KFAS to renv for DLM fingerprinting"
```

---

## Task 2: Annual means helper

**Files:**
- Create: `R/annual_means.R`
- Test: `tests/testthat/test-annual-means.R`

- [ ] **Step 2.1: Write `R/annual_means.R`**

```r
library(tidyverse)
library(lubridate)

#' Compute annual means from daily temperature data with completeness check.
#' @param df  tibble with `date` (Date) and `temp_c` (double)
#' @param min_completeness  default 0.82 (≈300 of 365 days, per spec §4.3)
annual_means <- function(df, min_completeness = 0.82) {
  stopifnot(all(c("date", "temp_c") %in% names(df)))
  df %>%
    dplyr::mutate(year = lubridate::year(.data$date),
                  is_leap = lubridate::leap_year(.data$year),
                  expected_days = ifelse(.data$is_leap, 366L, 365L)) %>%
    dplyr::group_by(.data$year, .data$expected_days) %>%
    dplyr::summarise(
      mean_temp_c = mean(.data$temp_c, na.rm = TRUE),
      n_obs = sum(!is.na(.data$temp_c)),
      .groups = "drop"
    ) %>%
    dplyr::mutate(completeness = n_obs / expected_days) %>%
    dplyr::filter(.data$completeness >= !!min_completeness) %>%
    dplyr::transmute(
      year = as.integer(.data$year),
      mean_temp_c = .data$mean_temp_c,
      n_days = as.integer(.data$n_obs),
      completeness = .data$completeness
    )
}

#' Convert monthly driver to annual mean.
annual_driver <- function(df) {
  stopifnot(all(c("year", "month", "value") %in% names(df)))
  df %>%
    dplyr::group_by(.data$year) %>%
    dplyr::summarise(value = mean(.data$value, na.rm = TRUE), .groups = "drop") %>%
    dplyr::transmute(year = as.integer(.data$year), value = .data$value)
}
```

- [ ] **Step 2.2: Write tests**

```r
library(testthat)
library(here)
source(here("R", "annual_means.R"))

test_that("annual_means computes correct mean for synthetic series", {
  df <- tibble::tibble(
    date = seq(as.Date("1950-01-01"), as.Date("1950-12-31"), by = "day"),
    temp_c = 10
  )
  out <- annual_means(df)
  expect_equal(nrow(out), 1L)
  expect_equal(out$year, 1950L)
  expect_equal(out$mean_temp_c, 10)
})

test_that("annual_means drops years below completeness threshold", {
  df <- tibble::tibble(
    date = seq(as.Date("1950-01-01"), as.Date("1950-04-30"), by = "day"),
    temp_c = 10
  )
  out <- annual_means(df, min_completeness = 0.82)
  expect_equal(nrow(out), 0L)
})

test_that("annual_driver collapses monthly to annual", {
  df <- tibble::tibble(
    year = rep(1950:1951, each = 12),
    month = rep(1:12, 2),
    value = c(rep(1, 12), rep(2, 12))
  )
  out <- annual_driver(df)
  expect_equal(nrow(out), 2L)
  expect_equal(out$value, c(1, 2))
})
```

- [ ] **Step 2.3: Run tests + commit**

```bash
R --no-save -e 'testthat::test_file("tests/testthat/test-annual-means.R")'
git add R/annual_means.R tests/testthat/test-annual-means.R
git commit -m "feat: add annual_means and annual_driver helpers"
```

---

## Task 3: Fingerprinting methods (Proxy-OF, TLS, DLM)

**Files:**
- Create: `R/02_fingerprinting.R`
- Test: `tests/testthat/test-fingerprinting.R`

- [ ] **Step 3.1: Write `R/02_fingerprinting.R`**

```r
library(tidyverse)
library(KFAS)

# null-coalesce
`%||%` <- function(a, b) if (is.null(a) || (length(a) == 1 && is.na(a))) b else a

#' Total Least Squares slope via SVD (errors-in-variables regression).
#' Returns the slope of y on x, accounting for noise in both axes.
tls_slope <- function(x, y) {
  ok <- is.finite(x) & is.finite(y)
  x <- x[ok]; y <- y[ok]
  if (length(x) < 5) return(NA_real_)
  X <- scale(cbind(x, y), scale = FALSE)
  sv <- svd(X)
  v2 <- sv$v[, ncol(sv$v)]
  if (abs(v2[1]) < 1e-12) return(NA_real_)
  -v2[1] / v2[2]
}

#' TLS regression with circular block bootstrap CI.
#' @return list with beta (point estimate) and ci (5%, 95%)
tls_with_ci <- function(x, y, block_len = 4, n_boot = 1500, seed = 20260424) {
  beta <- tls_slope(x, y)
  set.seed(seed)
  n <- length(x)
  starts <- sample.int(n, n_boot, replace = TRUE)
  betas <- vapply(starts, function(s) {
    idx <- ((s - 1) + 0:(n - 1)) %% n + 1
    tls_slope(x[idx], y[idx])
  }, numeric(1))
  ci <- stats::quantile(betas, c(0.05, 0.95), na.rm = TRUE)
  list(beta = beta, ci_lower = unname(ci[1]), ci_upper = unname(ci[2]),
       n_boot = n_boot, n_finite = sum(is.finite(betas)))
}

#' Proxy Optimal Fingerprinting via smoothing-spline forced-signal extraction.
#' Returns scaling factor β (= observed trend / forced trend) with CI from
#' circular block bootstrap of residuals.
proxy_of <- function(years, values, df_spline = NULL, block_len = 4,
                     n_boot = 1000, seed = 20260424) {
  ok <- is.finite(values)
  yr <- years[ok]; v <- values[ok]
  if (length(yr) < 10) return(list(beta = NA_real_, ci_lower = NA, ci_upper = NA,
                                    detected = FALSE, n_boot = 0))
  # Smoothing spline; GCV chooses df if NULL
  spl <- if (is.null(df_spline)) stats::smooth.spline(yr, v) else
                                 stats::smooth.spline(yr, v, df = df_spline)
  forced <- stats::predict(spl, yr)$y

  obs_trend <- as.numeric(stats::coef(stats::lm(v ~ yr))[2])
  forced_trend <- as.numeric(stats::coef(stats::lm(forced ~ yr))[2])
  beta_pt <- obs_trend / forced_trend

  set.seed(seed)
  resid <- v - forced
  n <- length(resid)
  n_blocks <- ceiling(n / block_len)
  betas <- numeric(n_boot)
  for (b in seq_len(n_boot)) {
    starts <- sample.int(n - block_len + 1, n_blocks, replace = TRUE)
    boot_res <- unlist(lapply(starts, function(s) resid[s:(s + block_len - 1)]))
    boot_res <- boot_res[seq_len(n)]
    boot_v <- forced + boot_res
    bt <- as.numeric(stats::coef(stats::lm(boot_v ~ yr))[2])
    betas[b] <- bt / forced_trend
  }
  ci <- stats::quantile(betas, c(0.05, 0.95), na.rm = TRUE)
  list(
    beta = beta_pt,
    ci_lower = unname(ci[1]),
    ci_upper = unname(ci[2]),
    detected = (ci[1] > 0),
    forced_trend_per_year = forced_trend,
    n_boot = n_boot
  )
}

#' DLM scaling factor for one driver via KFAS state-space model.
#' Model: y_t = α_t + γ x_t + ε_t  with α_t = α_{t-1} + η_t (random walk level)
#' Returns γ point estimate and 90% CI from filtering covariance.
dlm_one_driver <- function(y, x) {
  ok <- is.finite(y) & is.finite(x)
  y2 <- y; y2[!ok] <- NA   # KFAS handles NA via Kalman filter
  x2 <- x; x2[!ok] <- 0    # x can't be NA; weight via NA in y
  fit <- KFAS::SSModel(y2 ~ KFAS::SSMtrend(1, Q = NA) +
                              KFAS::SSMregression(~ x2, Q = 0),
                       H = NA)
  init <- log(stats::var(y2, na.rm = TRUE) + 1e-6)
  fit <- KFAS::fitSSM(fit, inits = c(init, init))
  kfs <- KFAS::KFS(fit$model, smoothing = c("state"))
  # Regression coefficient is the smoothed state for the regressor
  coef_idx <- which(colnames(kfs$alphahat) == "x2")
  if (length(coef_idx) == 0) return(list(gamma = NA_real_, ci_lower = NA, ci_upper = NA))
  gamma_t <- kfs$alphahat[, coef_idx]
  V_t <- kfs$V[coef_idx, coef_idx, ]
  # Use last (most-shrunk) timepoint as point estimate
  gamma <- gamma_t[length(gamma_t)]
  se    <- sqrt(V_t[length(V_t)])
  list(
    gamma = as.numeric(gamma),
    ci_lower = as.numeric(gamma - 1.645 * se),
    ci_upper = as.numeric(gamma + 1.645 * se),
    se = as.numeric(se)
  )
}

#' Run DLM for all (series × driver) combinations on annual data.
run_dlm_all <- function(annual_temp_table, drivers) {
  combos <- expand.grid(
    series_id = unique(annual_temp_table$series_id),
    driver = names(drivers),
    stringsAsFactors = FALSE
  )
  purrr::pmap_dfr(combos, function(series_id, driver) {
    sub <- annual_temp_table |> dplyr::filter(.data$series_id == !!series_id)
    drv <- drivers[[driver]]
    j <- dplyr::inner_join(sub, drv, by = "year")
    res <- dlm_one_driver(j$mean_temp_c, j$value)
    tibble::tibble(
      series_id = series_id, driver = driver,
      gamma = res$gamma, ci_lower = res$ci_lower, ci_upper = res$ci_upper,
      detected = res$ci_lower > 0
    )
  })
}

#' Run TLS for all (series × driver) combinations.
run_tls_all <- function(annual_temp_table, drivers, block_len = 4, n_boot = 1500) {
  combos <- expand.grid(
    series_id = unique(annual_temp_table$series_id),
    driver = names(drivers),
    stringsAsFactors = FALSE
  )
  purrr::pmap_dfr(combos, function(series_id, driver) {
    sub <- annual_temp_table |> dplyr::filter(.data$series_id == !!series_id)
    drv <- drivers[[driver]]
    j <- dplyr::inner_join(sub, drv, by = "year")
    res <- tls_with_ci(j$value, j$mean_temp_c, block_len = block_len, n_boot = n_boot)
    tibble::tibble(
      series_id = series_id, driver = driver,
      beta = res$beta, ci_lower = res$ci_lower, ci_upper = res$ci_upper,
      detected = res$ci_lower > 0
    )
  })
}

#' Run Proxy-OF (smoothing-spline forced-signal extraction) for each series.
run_of_all <- function(annual_temp_table, df_spline = NULL,
                       block_len = 4, n_boot = 1000) {
  series_ids <- unique(annual_temp_table$series_id)
  purrr::map_dfr(series_ids, function(sid) {
    sub <- annual_temp_table |> dplyr::filter(.data$series_id == !!sid) |>
           dplyr::arrange(.data$year)
    res <- proxy_of(sub$year, sub$mean_temp_c, df_spline = df_spline,
                    block_len = block_len, n_boot = n_boot)
    tibble::tibble(
      series_id = sid,
      beta = res$beta, ci_lower = res$ci_lower, ci_upper = res$ci_upper,
      detected = res$detected,
      forced_trend_per_year = res$forced_trend_per_year
    )
  })
}

write_fingerprinting_outputs <- function(dlm_df, tls_df, of_df, paths) {
  for (p in paths) dir.create(dirname(p), recursive = TRUE, showWarnings = FALSE)
  readr::write_csv(dlm_df, paths$dlm)
  readr::write_csv(tls_df, paths$tls)
  readr::write_csv(of_df,  paths$of)
  paths
}
```

- [ ] **Step 3.2: Write tests**

```r
library(testthat)
library(here)
source(here("R", "02_fingerprinting.R"))

test_that("tls_slope recovers known slope from synthetic clean data", {
  set.seed(1)
  x <- 1:100
  y <- 2 * x + rnorm(100, sd = 0.1)
  expect_equal(tls_slope(x, y), 2, tolerance = 0.05)
})

test_that("tls_with_ci returns finite CI", {
  set.seed(2)
  x <- 1:75; y <- 1.5 * x + rnorm(75, sd = 1)
  res <- tls_with_ci(x, y, block_len = 4, n_boot = 200)
  expect_true(is.finite(res$beta))
  expect_true(is.finite(res$ci_lower))
  expect_true(is.finite(res$ci_upper))
  expect_true(res$ci_lower < res$beta && res$beta < res$ci_upper)
})

test_that("proxy_of detects warming signal in synthetic ramp", {
  set.seed(3)
  yr <- 1950:2024
  vals <- 5 + (yr - 1950) * 0.03 + rnorm(75, sd = 0.4)
  res <- proxy_of(yr, vals, n_boot = 200)
  expect_true(res$detected)
  expect_true(res$beta > 0)
})

test_that("dlm_one_driver returns finite gamma for synthetic GMST → T link", {
  set.seed(4)
  n <- 75
  gmst <- cumsum(rnorm(n, mean = 0.01, sd = 0.05))   # rising trend
  y <- 5 + 1.8 * gmst + rnorm(n, sd = 0.2)
  res <- dlm_one_driver(y, gmst)
  expect_true(is.finite(res$gamma))
  expect_true(res$gamma > 0)
})

test_that("run_dlm_all returns one row per (series × driver)", {
  set.seed(5)
  annual <- tibble::tibble(
    series_id = rep(c("a", "b"), each = 30),
    year = rep(1990:2019, 2),
    mean_temp_c = rnorm(60)
  )
  drivers <- list(
    GMST = tibble::tibble(year = 1990:2019, value = rnorm(30)),
    NAO  = tibble::tibble(year = 1990:2019, value = rnorm(30))
  )
  out <- run_dlm_all(annual, drivers)
  expect_equal(nrow(out), 4L)
  expect_setequal(out$driver, c("GMST", "NAO"))
})
```

- [ ] **Step 3.3: Run tests + commit**

```bash
R --no-save -e 'testthat::test_file("tests/testthat/test-fingerprinting.R")'
git add R/02_fingerprinting.R tests/testthat/test-fingerprinting.R
git commit -m "feat: add Proxy-OF + TLS + DLM fingerprinting methods"
```

---

## Task 4: Counterfactual reconstruction

**Files:**
- Create: `R/02_counterfactual.R`
- Test: `tests/testthat/test-counterfactual.R`

**Methodology:** Per spec §3, counterfactual T = observed T − Σ γ_d × (driver_d − driver_d_baseline_mean), where γ_d are DLM coefficients for d ∈ {GMST, AMO}. Daily counterfactual is built by interpolating the monthly driver index to daily resolution, then applying the same scaling.

- [ ] **Step 4.1: Write `R/02_counterfactual.R`**

```r
library(tidyverse)
library(lubridate)

#' Interpolate a monthly driver index to daily resolution.
monthly_to_daily <- function(driver_df, start_date, end_date) {
  stopifnot(all(c("year", "month", "value") %in% names(driver_df)))
  driver_df <- driver_df |> dplyr::arrange(.data$year, .data$month) |>
    dplyr::mutate(date = lubridate::ymd(sprintf("%04d-%02d-15",
                                                 .data$year, .data$month)))
  daily <- tibble::tibble(date = seq(as.Date(start_date), as.Date(end_date), by = "day"))
  out <- dplyr::left_join(daily, driver_df[, c("date", "value")], by = "date") |>
    dplyr::mutate(value = stats::approx(driver_df$date, driver_df$value,
                                         xout = .data$date, rule = 2)$y)
  out[, c("date", "value")]
}

#' Build counterfactual daily temperature.
#' @param obs_df  tibble with date, temp_c (canonical)
#' @param drivers list of daily driver tibbles (date, value), one per element
#' @param gammas  named numeric vector of DLM scaling factors per driver
#' @param baseline_means  named numeric vector of driver means over baseline
#' @return tibble with date, temp_c, temp_c_cf
build_counterfactual <- function(obs_df, drivers, gammas, baseline_means) {
  stopifnot(all(names(gammas) %in% names(drivers)))
  out <- obs_df
  out$temp_c_cf <- out$temp_c
  for (drv in names(gammas)) {
    drv_daily <- drivers[[drv]]
    j <- dplyr::left_join(out, drv_daily, by = "date", suffix = c("", paste0("_", drv)))
    drv_centred <- j[[paste0("value_", drv)]] %||% j$value
    out$temp_c_cf <- out$temp_c_cf - gammas[[drv]] * (drv_centred - baseline_means[[drv]])
  }
  out
}

`%||%` <- function(a, b) if (is.null(a)) b else a

#' Compute attributable MHW days as difference between observed-MHW and
#' counterfactual-MHW counts per series-year.
#' Uses the simple Hobday-style threshold check (≥90th percentile of baseline,
#' ≥5 consecutive days). Full MHW detection lives in Plan 4; this is a
#' stripped-down version sufficient for the counterfactual headline number.
count_mhw_days_simple <- function(temp_c, dates, baseline_dates, baseline_temps,
                                  pct = 90, min_days = 5L) {
  base_thr <- stats::quantile(baseline_temps[!is.na(baseline_temps)],
                              probs = pct / 100, na.rm = TRUE)
  exceed <- temp_c > base_thr
  exceed[is.na(exceed)] <- FALSE
  rl <- rle(exceed)
  out <- rep(FALSE, length(exceed))
  pos <- 1L
  for (i in seq_along(rl$lengths)) {
    if (rl$values[i] && rl$lengths[i] >= min_days) {
      out[pos:(pos + rl$lengths[i] - 1)] <- TRUE
    }
    pos <- pos + rl$lengths[i]
  }
  out
}

summarise_counterfactual <- function(cf_df, baseline_window) {
  base <- cf_df |> dplyr::filter(lubridate::year(.data$date) >= baseline_window[1],
                                  lubridate::year(.data$date) <= baseline_window[2])
  obs_mhw <- count_mhw_days_simple(cf_df$temp_c, cf_df$date,
                                    base$date, base$temp_c)
  cf_mhw  <- count_mhw_days_simple(cf_df$temp_c_cf, cf_df$date,
                                    base$date, base$temp_c)
  cf_df |>
    dplyr::mutate(year = lubridate::year(.data$date),
                  obs_mhw = obs_mhw,
                  cf_mhw = cf_mhw) |>
    dplyr::group_by(.data$year) |>
    dplyr::summarise(
      obs_mhw_days = sum(.data$obs_mhw),
      cf_mhw_days = sum(.data$cf_mhw),
      attributable_days = .data$obs_mhw_days - .data$cf_mhw_days,
      .groups = "drop"
    )
}
```

- [ ] **Step 4.2: Write tests**

```r
library(testthat)
library(here)
source(here("R", "02_counterfactual.R"))

test_that("monthly_to_daily produces continuous daily series", {
  drv <- tibble::tibble(year = c(1950, 1950, 1950),
                        month = c(1, 2, 3),
                        value = c(0, 1, 2))
  out <- monthly_to_daily(drv, "1950-01-15", "1950-03-15")
  expect_equal(nrow(out), 60L)
  expect_equal(out$value[1], 0, tolerance = 0.05)
  expect_equal(out$value[nrow(out)], 2, tolerance = 0.05)
})

test_that("build_counterfactual subtracts gamma * (driver - baseline_mean)", {
  obs <- tibble::tibble(date = as.Date("2020-01-01") + 0:9,
                        temp_c = rep(10, 10))
  drv_daily <- tibble::tibble(date = obs$date, value = rep(2, 10))
  out <- build_counterfactual(obs, list(GMST = drv_daily),
                              gammas = list(GMST = 1.5),
                              baseline_means = list(GMST = 0))
  # T_cf = 10 - 1.5 * (2 - 0) = 7
  expect_true(all(out$temp_c_cf == 7))
})

test_that("count_mhw_days_simple detects ≥5-day exceedances", {
  temp <- c(rep(20, 3), rep(30, 5), rep(20, 5))
  base <- rep(20, 100)
  out <- count_mhw_days_simple(temp, NULL, NULL, base, pct = 90, min_days = 5)
  expect_equal(sum(out), 5L)
})
```

- [ ] **Step 4.3: Run tests + commit**

```bash
R --no-save -e 'testthat::test_file("tests/testthat/test-counterfactual.R")'
git add R/02_counterfactual.R tests/testthat/test-counterfactual.R
git commit -m "feat: add counterfactual reconstruction with daily driver interpolation"
```

---

## Task 5: Wire into `_targets.R`

**Files:**
- Modify: `_targets.R`

- [ ] **Step 5.1: Add packages and source new files**

In `tar_option_set(packages = c(...))` add `"KFAS"`. In source-block at top add:
```r
source("R/annual_means.R")
source("R/02_fingerprinting.R")
source("R/02_counterfactual.R")
```

- [ ] **Step 5.2: Append targets before `session_info`**

```r
  # --- Annual means (for fingerprinting) ---------------------------------
  tar_target(annual_sd22_surface,
             annual_means(sd22_surface) |> dplyr::mutate(series_id = "sd22_surface", .before = 1)),
  tar_target(annual_sd22_bottom,
             annual_means(sd22_bottom)  |> dplyr::mutate(series_id = "sd22_bottom",  .before = 1)),
  tar_target(annual_sd24_surface,
             annual_means(sd24_surface) |> dplyr::mutate(series_id = "sd24_surface", .before = 1)),
  tar_target(annual_sd24_bottom,
             annual_means(sd24_bottom)  |> dplyr::mutate(series_id = "sd24_bottom",  .before = 1)),
  tar_target(
    annual_temp_table,
    dplyr::bind_rows(annual_sd22_surface, annual_sd22_bottom,
                     annual_sd24_surface, annual_sd24_bottom)
  ),
  tar_target(
    annual_means_csv,
    {
      readr::write_csv(annual_temp_table, here::here("outputs", "tables", "annual_means.csv"))
      here::here("outputs", "tables", "annual_means.csv")
    },
    format = "file"
  ),
  tar_target(annual_gmst, annual_driver(gmst_monthly)),
  tar_target(annual_nao,  annual_driver(nao_monthly)),
  tar_target(annual_amo,  annual_driver(amo_monthly)),
  tar_target(driver_list,
             list(GMST = annual_gmst, NAO = annual_nao, AMO = annual_amo)),

  # --- Fingerprinting -----------------------------------------------------
  tar_target(fp_dlm, run_dlm_all(annual_temp_table, driver_list)),
  tar_target(fp_tls, run_tls_all(annual_temp_table, driver_list,
                                  block_len = 4, n_boot = 1500)),
  tar_target(fp_of,  run_of_all(annual_temp_table, n_boot = 1000)),
  tar_target(
    fingerprinting_csvs,
    write_fingerprinting_outputs(
      fp_dlm, fp_tls, fp_of,
      list(dlm = here::here("outputs", "tables", "fingerprinting_dlm.csv"),
           tls = here::here("outputs", "tables", "fingerprinting_tls.csv"),
           of  = here::here("outputs", "tables", "fingerprinting_of.csv"))
    )
  ),

  # --- Counterfactual reconstruction (GMST + AMO via DLM coeffs) ---------
  tar_target(
    daily_gmst,
    monthly_to_daily(gmst_monthly,
                     series_config$date_range$start,
                     series_config$date_range$end)
  ),
  tar_target(
    daily_amo,
    monthly_to_daily(amo_monthly,
                     series_config$date_range$start,
                     series_config$date_range$end)
  ),
  tar_target(
    cf_baseline_means,
    {
      bw <- parameters$baselines$primary
      list(
        GMST = mean(annual_gmst$value[annual_gmst$year >= bw[1] &
                                       annual_gmst$year <= bw[2]], na.rm = TRUE),
        AMO  = mean(annual_amo$value[annual_amo$year >= bw[1] &
                                      annual_amo$year <= bw[2]], na.rm = TRUE)
      )
    }
  ),
  tar_target(
    cf_gammas,
    {
      g_gmst <- fp_dlm |> dplyr::filter(.data$driver == "GMST")
      g_amo  <- fp_dlm |> dplyr::filter(.data$driver == "AMO")
      stats::setNames(
        list(
          stats::setNames(g_gmst$gamma, g_gmst$series_id),
          stats::setNames(g_amo$gamma,  g_amo$series_id)
        ),
        c("GMST", "AMO")
      )
    }
  ),
  tar_target(
    counterfactual_summary,
    {
      drivers <- list(GMST = daily_gmst, AMO = daily_amo)
      bw <- parameters$baselines$primary
      series_data <- list(
        sd22_surface = sd22_surface, sd22_bottom = sd22_bottom,
        sd24_surface = sd24_surface, sd24_bottom = sd24_bottom
      )
      out <- purrr::imap_dfr(series_data, function(obs, sid) {
        gammas <- list(
          GMST = cf_gammas$GMST[[sid]],
          AMO  = cf_gammas$AMO[[sid]]
        )
        cf <- build_counterfactual(obs, drivers, gammas, cf_baseline_means)
        s <- summarise_counterfactual(cf, bw)
        s$series_id <- sid
        s
      })
      readr::write_csv(out, here::here("outputs", "tables", "counterfactual_summary.csv"))
      out
    }
  ),
  tar_target(
    counterfactual_summary_csv,
    here::here("outputs", "tables", "counterfactual_summary.csv"),
    format = "file"
  ),

  # --- Numbers manifest (Phase 3) ----------------------------------------
  tar_target(
    numbers_phase3,
    {
      updates <- list()
      for (i in seq_len(nrow(fp_dlm))) {
        r <- fp_dlm[i, ]
        prefix <- sprintf("fp.dlm.%s.%s", r$series_id, tolower(r$driver))
        updates[[paste0(prefix, ".gamma")]] <- r$gamma
        updates[[paste0(prefix, ".ci_lower")]] <- r$ci_lower
        updates[[paste0(prefix, ".ci_upper")]] <- r$ci_upper
        updates[[paste0(prefix, ".detected")]] <- r$detected
      }
      # Range summaries
      for (drv in c("GMST", "NAO", "AMO")) {
        sub <- fp_dlm |> dplyr::filter(.data$driver == drv)
        updates[[sprintf("fp.dlm.%s.range_min", tolower(drv))]] <- min(sub$gamma, na.rm = TRUE)
        updates[[sprintf("fp.dlm.%s.range_max", tolower(drv))]] <- max(sub$gamma, na.rm = TRUE)
      }
      # Counterfactual headline: total attributable MHW days post-2010
      cf <- counterfactual_summary
      post <- cf |> dplyr::filter(.data$year >= 2010)
      per_series <- post |> dplyr::group_by(.data$series_id) |>
        dplyr::summarise(total_attributable = sum(.data$attributable_days, na.rm = TRUE),
                         .groups = "drop")
      for (i in seq_len(nrow(per_series))) {
        updates[[sprintf("counterfactual.attributable_mhw_days_post2010.%s",
                         per_series$series_id[i])]] <- per_series$total_attributable[i]
      }
      updates[["counterfactual.attributable_mhw_days_post2010.range_min"]] <-
        min(per_series$total_attributable, na.rm = TRUE)
      updates[["counterfactual.attributable_mhw_days_post2010.range_max"]] <-
        max(per_series$total_attributable, na.rm = TRUE)
      update_numbers(updates)
    },
    format = "file"
  ),
```

- [ ] **Step 5.3: Run pipeline**

```bash
R --no-save -e 'targets::tar_make()'
```

Expected runtime: ~3–8 min (DLM × 12 + TLS bootstrap × 12 + OF bootstrap × 4).

- [ ] **Step 5.4: Sanity check**

```bash
R --no-save -e '
nums <- jsonlite::read_json("outputs/numbers.json", simplifyVector = TRUE)
cat("DLM γ ranges (outline says NAO 1.49-1.81, AMO 1.59-1.96):\n")
cat("  GMST:", round(nums$fp.dlm.gmst.range_min, 2), "-", round(nums$fp.dlm.gmst.range_max, 2), "\n")
cat("  NAO :", round(nums$fp.dlm.nao.range_min, 2),  "-", round(nums$fp.dlm.nao.range_max, 2),  "\n")
cat("  AMO :", round(nums$fp.dlm.amo.range_min, 2),  "-", round(nums$fp.dlm.amo.range_max, 2),  "\n\n")
cat("Counterfactual attributable MHW days post-2010 (outline says 100-160 per series):\n")
cat("  Range:", nums$counterfactual.attributable_mhw_days_post2010.range_min,
    "-", nums$counterfactual.attributable_mhw_days_post2010.range_max, "\n")
'
```

Sanity targets:
- DLM NAO γ ≈ 1.49–1.81
- DLM AMO γ ≈ 1.59–1.96
- DLM GMST γ ≈ 1.38 (only SD22 bottom expected to detect; others may absorb GMST into latent level)
- Counterfactual attributable: 100–160 days/series post-2010 *per year*. Pipeline outputs total post-2010, so divide by 15 years for per-year comparison.

If DLM γ values differ wildly (factor-of-2 or more), investigate before locking.

- [ ] **Step 5.5: Commit**

```bash
git add _targets.R outputs/tables/annual_means.csv outputs/tables/fingerprinting_*.csv outputs/tables/counterfactual_summary.csv outputs/numbers.json
git commit -m "feat: build fingerprinting (DLM/TLS/OF) + counterfactual"
```

---

## Task 6: Render fingerprinting report

**Files:**
- Create: `R/render_fingerprinting_report.R`
- Modify: `_targets.R`

- [ ] **Step 6.1: Write `R/render_fingerprinting_report.R`**

```r
library(tidyverse)
library(here)

render_fingerprinting_report <- function(fp_dlm, fp_tls, fp_of, cf_summary, out_path) {
  lines <- c(
    "# Fingerprinting Report",
    "",
    sprintf("**Generated:** %s", format(Sys.time(), "%Y-%m-%d %H:%M:%S %Z")),
    "",
    "## 1. Headline: DLM (KFAS state-space)",
    "",
    "Scaling factor γ per (series × driver). 90% CI from filtering covariance.",
    "Detected = CI excludes zero.",
    "",
    "| Series | Driver | γ | 90% CI | Detected |",
    "|---|---|---|---|---|"
  )
  for (i in seq_len(nrow(fp_dlm))) {
    r <- fp_dlm[i, ]
    lines <- c(lines, sprintf("| %s | %s | %.2f | [%.2f, %.2f] | %s |",
                              r$series_id, r$driver, r$gamma,
                              r$ci_lower, r$ci_upper,
                              ifelse(r$detected, "**yes**", "no")))
  }

  lines <- c(lines, "",
             "## 2. Sensitivity: TLS",
             "",
             "| Series | Driver | β | 90% CI | Detected |",
             "|---|---|---|---|---|")
  for (i in seq_len(nrow(fp_tls))) {
    r <- fp_tls[i, ]
    lines <- c(lines, sprintf("| %s | %s | %.2f | [%.2f, %.2f] | %s |",
                              r$series_id, r$driver, r$beta,
                              r$ci_lower, r$ci_upper,
                              ifelse(r$detected, "yes", "no")))
  }

  lines <- c(lines, "",
             "## 3. Sensitivity: Proxy-OF",
             "",
             "| Series | β | 90% CI | Detected |",
             "|---|---|---|---|")
  for (i in seq_len(nrow(fp_of))) {
    r <- fp_of[i, ]
    lines <- c(lines, sprintf("| %s | %.2f | [%.2f, %.2f] | %s |",
                              r$series_id, r$beta, r$ci_lower, r$ci_upper,
                              ifelse(r$detected, "yes", "no")))
  }

  lines <- c(lines, "",
             "## 4. Counterfactual reconstruction (GMST + AMO removed)",
             "",
             "Attributable MHW days per series since 2010:",
             "",
             "| Series | Total post-2010 | Avg per year |",
             "|---|---|---|")
  cf_post <- cf_summary |> dplyr::filter(.data$year >= 2010) |>
    dplyr::group_by(.data$series_id) |>
    dplyr::summarise(total = sum(.data$attributable_days, na.rm = TRUE),
                     n_years = dplyr::n(),
                     .groups = "drop")
  for (i in seq_len(nrow(cf_post))) {
    lines <- c(lines, sprintf("| %s | %d | %.1f |",
                              cf_post$series_id[i],
                              as.integer(cf_post$total[i]),
                              cf_post$total[i] / cf_post$n_years[i]))
  }

  lines <- c(lines, "",
             "## 5. Method comparison",
             "",
             "TLS produces large AMO scaling factors (variance-driven artefact);",
             "DLM separates AMO from latent trend more conservatively. Headline values",
             "use DLM. TLS retained as Extended Data sensitivity.")

  dir.create(dirname(out_path), recursive = TRUE, showWarnings = FALSE)
  writeLines(lines, out_path)
  out_path
}
```

- [ ] **Step 6.2: Wire into `_targets.R`**

Append before `session_info`:
```r
  tar_target(
    fingerprinting_report,
    {
      source(here::here("R", "render_fingerprinting_report.R"))
      render_fingerprinting_report(
        fp_dlm, fp_tls, fp_of, counterfactual_summary,
        here::here("outputs", "reports", "fingerprinting_report.md")
      )
    },
    format = "file"
  ),
```

- [ ] **Step 6.3: Run + commit**

```bash
R --no-save -e 'targets::tar_make()'
cat outputs/reports/fingerprinting_report.md
git add R/render_fingerprinting_report.R _targets.R outputs/reports/fingerprinting_report.md
git commit -m "feat: render fingerprinting report"
```

---

## Task 7: Full test suite + tag

- [ ] **Step 7.1: Run tests**

```bash
R --no-save -e 'testthat::test_dir("tests/testthat")'
```

Expected: 80+ assertions pass (69 from earlier + ~14 new).

- [ ] **Step 7.2: Verify exit-gate artefacts exist**

```bash
ls outputs/tables/annual_means.csv outputs/tables/fingerprinting_dlm.csv outputs/tables/fingerprinting_tls.csv outputs/tables/fingerprinting_of.csv outputs/tables/counterfactual_summary.csv outputs/reports/fingerprinting_report.md
```

- [ ] **Step 7.3: Tag (after Christian sign-off)**

```bash
git tag -a phase-3-fingerprinting-lock -m "Fingerprinting locked: DLM headline (γ per series×driver), TLS+OF sensitivities, GMST+AMO counterfactual reconstruction"
```

---

## Exit gate

- [ ] `tar_make()` runs cleanly
- [ ] `testthat::test_dir("tests/testthat")` zero failures
- [ ] All 6 output artefacts in Step 7.2 exist
- [ ] DLM γ values for NAO and AMO within ±0.5 of outline ranges (NAO 1.49–1.81, AMO 1.59–1.96)
- [ ] Counterfactual attributable MHW days per year per series within ±50% of outline range (100–160)
- [ ] Christian reviewed `fingerprinting_report.md` and approved
- [ ] `git tag` shows `phase-3-fingerprinting-lock`

When ticked: ready for Plan 4 (Probabilistic + EVA).
