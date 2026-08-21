library(tidyverse)
library(lubridate)

#' Remove the day-of-year climatology, leaving synoptic-scale ("weather")
#' anomalies. Raw daily sea temperature is dominated by the deterministic
#' annual cycle, which would otherwise swamp an ACF-based decorrelation
#' estimate with seasonal-cycle correlation rather than genuine weather-scale
#' persistence (a day in summer resembles the next summer day regardless of
#' any synoptic persistence at all).
deseasonalize <- function(dates, values) {
  doy <- lubridate::yday(dates)
  clim <- stats::ave(values, doy, FUN = function(v) mean(v, na.rm = TRUE))
  values - clim
}

#' Estimate a decorrelation block length (in days) from a daily series' own
#' ACF: the first lag at which the autocorrelation drops below 1/e (~0.37),
#' the conventional decorrelation-timescale definition. Falls back to
#' `max_lag` if the ACF never drops below threshold within it, and to 1
#' (equivalent to the old IID bootstrap) if the series is too short to
#' estimate an ACF out to `max_lag`. Callers should pass a deseasonalized
#' series (see `deseasonalize()`) so the estimate reflects synoptic-scale
#' persistence rather than the annual cycle.
#' `max_lag = 90` (~3 months) is deliberately generous: some bottom-water
#' anomalies (deep, stratification-buffered) decorrelate slower than this,
#' but a series this short (15-75 yr) cannot reliably distinguish "very long
#' but finite" persistence from residual non-stationarity at longer lags. A
#' value at the cap is therefore a floor, not a point estimate - if anything
#' it understates persistence, so the resulting CI is still conservative.
decorrelation_block_length <- function(x, max_lag = 90, threshold = exp(-1)) {
  x <- x[!is.na(x)]
  if (length(x) < max_lag * 3) return(1L)
  ac <- stats::acf(x, lag.max = max_lag, plot = FALSE)$acf[-1]  # drop lag 0 (=1 by definition)
  below <- which(ac < threshold)
  if (length(below) == 0L) return(as.integer(max_lag))
  as.integer(below[1])
}

#' Block-bootstrap resample: concatenate randomly-drawn contiguous blocks of
#' `block_size` (with replacement) until reaching length(x). Preserves local
#' autocorrelation within each block while breaking it across block
#' boundaries. `block_size = 1` reduces to ordinary IID resampling.
block_resample <- function(x, block_size) {
  n <- length(x)
  if (block_size <= 1L) return(sample(x, n, replace = TRUE))
  block_size <- min(block_size, n)
  n_blocks <- ceiling(n / block_size)
  starts <- sample.int(n - block_size + 1L, n_blocks, replace = TRUE)
  out <- unlist(lapply(starts, function(s) x[s:(s + block_size - 1L)]))
  out[seq_len(n)]
}

#' Compute Probability Ratio + Fraction of Attributable Risk for one series.
#' Bootstrap CIs use a block bootstrap (reviewer Stage 2, Task 2.2): daily sea
#' temperature is strongly autocorrelated, so resampling individual days (as
#' if independent) understates the true sampling variability and produces
#' implausibly tight CIs. Block length is estimated separately for the
#' reference and current periods from each period's own ACF decorrelation
#' timescale. Point estimates (p0, p1, pr, far) are computed once from the
#' actual data and are unaffected by the bootstrap method; only the CIs widen.
compute_pr_far_one <- function(df, ref_period, current_period,
                               threshold_pct = 90, n_boot = 10000,
                               seed = 20260424) {
  set.seed(seed)
  ref_in <- lubridate::year(df$date) >= ref_period[1] & lubridate::year(df$date) <= ref_period[2]
  cur_in <- lubridate::year(df$date) >= current_period[1] & lubridate::year(df$date) <= current_period[2]
  ref_dates <- df$date[ref_in]; ref_t <- df$temp_c[ref_in]
  cur_dates <- df$date[cur_in]; cur_t <- df$temp_c[cur_in]
  ref_dates <- ref_dates[!is.na(ref_t)]; ref_t <- ref_t[!is.na(ref_t)]
  cur_dates <- cur_dates[!is.na(cur_t)]; cur_t <- cur_t[!is.na(cur_t)]

  threshold <- stats::quantile(ref_t, probs = threshold_pct / 100, na.rm = TRUE)
  p0 <- mean(ref_t > threshold)
  p1 <- mean(cur_t > threshold)

  pr <- if (p0 > 0) p1 / p0 else NA_real_
  far <- if (!is.na(pr) && pr > 0) 1 - 1 / pr else NA_real_

  # Block length from the deseasonalized (weather-scale) anomaly, not the raw
  # series - raw daily temperature's ACF is dominated by the deterministic
  # annual cycle and would otherwise inflate the estimated block length.
  block_ref <- decorrelation_block_length(deseasonalize(ref_dates, ref_t))
  block_cur <- decorrelation_block_length(deseasonalize(cur_dates, cur_t))

  pr_boot <- replicate(n_boot, {
    rb <- block_resample(ref_t, block_ref)
    cb <- block_resample(cur_t, block_cur)
    thr <- stats::quantile(rb, probs = threshold_pct / 100)
    p0b <- mean(rb > thr); p1b <- mean(cb > thr)
    if (p0b > 0) p1b / p0b else NA_real_
  })
  pr_ci <- stats::quantile(pr_boot, c(0.05, 0.95), na.rm = TRUE)

  ks <- suppressWarnings(stats::ks.test(ref_t, cur_t))

  list(
    threshold = unname(threshold),
    p0 = p0, p1 = p1, pr = pr, far = far,
    pr_ci_lower = unname(pr_ci[1]), pr_ci_upper = unname(pr_ci[2]),
    ks_statistic = unname(ks$statistic), ks_pvalue = ks$p.value,
    n_ref = length(ref_t), n_cur = length(cur_t),
    block_length_ref = block_ref, block_length_cur = block_cur
  )
}

#' Run PR/FAR for all series.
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
      n_ref = res$n_ref, n_cur = res$n_cur,
      block_length_ref = res$block_length_ref, block_length_cur = res$block_length_cur
    )
  })
}

write_probabilistic <- function(df, out_path) {
  dir.create(dirname(out_path), recursive = TRUE, showWarnings = FALSE)
  readr::write_csv(df, out_path)
  out_path
}
