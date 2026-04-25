library(tidyverse)
library(lubridate)

#' Compute Probability Ratio + Fraction of Attributable Risk for one series.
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

  pr_boot <- replicate(n_boot, {
    rb <- sample(ref_t, length(ref_t), replace = TRUE)
    cb <- sample(cur_t, length(cur_t), replace = TRUE)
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
    n_ref = length(ref_t), n_cur = length(cur_t)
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
      n_ref = res$n_ref, n_cur = res$n_cur
    )
  })
}

write_probabilistic <- function(df, out_path) {
  dir.create(dirname(out_path), recursive = TRUE, showWarnings = FALSE)
  readr::write_csv(df, out_path)
  out_path
}
