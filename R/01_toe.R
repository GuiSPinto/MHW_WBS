library(tidyverse)
library(lubridate)
library(boot)

# null-coalesce helper
`%||%` <- function(a, b) if (is.null(a) || is.na(a)) b else a

#' LOWESS-smooth a time series.
lowess_signal <- function(years, values, f) {
  fit <- stats::lowess(years, values, f = f)
  tibble::tibble(year = fit$x, signal = fit$y)
}

#' Compute baseline mean and SD over a window.
#' Per spec §4.2 (Hawkins & Sutton 2012): baseline_mean is mean of LOWESS signal
#' during baseline window; baseline_sd is SD of residuals (values - signal) during
#' baseline window. Variability of forced signal is excluded from the noise estimate.
#'
#' `sigma_window` decouples the two baseline roles (reviewer Stage 1, Task 2): when
#' supplied, sigma is computed on detrended residuals within `sigma_window` instead of
#' `[baseline_start, baseline_end]`, while the reference level mu always comes from the
#' latter. This lets sigma draw on a window (e.g. a recent one) that would be invalid as
#' a mu reference without contaminating the estimand. NULL (default) keeps mu and sigma
#' on the same window, i.e. the original behaviour.
baseline_stats <- function(years, values, baseline_start, baseline_end, signal = NULL,
                            sigma_window = NULL) {
  in_base <- years >= baseline_start & years <= baseline_end
  if (is.null(signal)) {
    # Backward-compatible: if no signal supplied, use values directly.
    # Used by tests; production callers should pass `signal`.
    return(list(
      mean = mean(values[in_base], na.rm = TRUE),
      sd = stats::sd(values[in_base], na.rm = TRUE),
      n = sum(!is.na(values[in_base]))
    ))
  }
  residuals <- values - signal
  in_sigma <- if (is.null(sigma_window)) in_base else (years >= sigma_window[1] & years <= sigma_window[2])
  list(
    mean = mean(signal[in_base], na.rm = TRUE),
    sd = stats::sd(residuals[in_sigma], na.rm = TRUE),
    n = sum(!is.na(residuals[in_sigma]))
  )
}

#' Detect ToE: first year where smoothed signal exceeds baseline_mean + sigma*baseline_sd
#' for at least min_persistence consecutive years.
detect_toe <- function(signal_years, signal_values,
                       baseline_mean, baseline_sd,
                       sigma = 2.0, min_persistence = 5L) {
  if (is.na(baseline_mean) || is.na(baseline_sd)) return(NA_integer_)
  threshold <- baseline_mean + sigma * baseline_sd
  exceedance <- signal_values > threshold
  exceedance[is.na(exceedance)] <- FALSE  # undefined comparisons cannot count as exceedance

  if (!any(exceedance)) return(NA_integer_)
  rl <- rle(exceedance)
  pos <- 1L
  for (i in seq_along(rl$lengths)) {
    if (rl$values[i] && rl$lengths[i] >= min_persistence) {
      return(as.integer(signal_years[pos]))
    }
    pos <- pos + rl$lengths[i]
  }
  NA_integer_
}

#' Whether the signal stays above `threshold` for every year from `toe_year`
#' onward (reviewer Stage 2, Task 2.1). `detect_toe()` only requires 5
#' consecutive years to LATCH emergence and never checks what happens
#' afterward, so a signal can dip back below threshold post-ToE while still
#' being reported as emerged; this flags that so "permanently emerged" claims
#' can be qualified where they don't hold.
check_permanence <- function(signal_years, signal_values, threshold, toe_year) {
  if (is.na(toe_year)) return(NA)
  after <- signal_years >= toe_year
  if (!any(after)) return(NA)
  all(signal_values[after] > threshold, na.rm = TRUE)
}

#' Block bootstrap: resample residuals in blocks of `block_size` years.
block_bootstrap_toe <- function(years, values, signal,
                                baseline_start, baseline_end,
                                sigma, min_persistence, block_size, n_boot,
                                seed = NULL, sigma_window = NULL) {
  if (!is.null(seed)) set.seed(seed)
  residuals <- values - signal
  n <- length(residuals)
  n_blocks <- ceiling(n / block_size)

  toe_samples <- integer(n_boot)
  for (b in seq_len(n_boot)) {
    starts <- sample.int(n - block_size + 1, n_blocks, replace = TRUE)
    boot_res <- unlist(lapply(starts, function(s) residuals[s:(s + block_size - 1)]))
    boot_res <- boot_res[seq_len(n)]
    boot_values <- signal + boot_res

    boot_signal <- lowess_signal(years, boot_values, f = 0.15)$signal
    bs <- baseline_stats(years, boot_values, baseline_start, baseline_end, boot_signal,
                          sigma_window = sigma_window)

    toe_samples[b] <- detect_toe(years, boot_signal, bs$mean, bs$sd,
                                  sigma, min_persistence) %||% NA_integer_
  }
  toe_samples
}

#' Run ToE for one series-season-baseline combination.
#' `sigma_baseline_window` optionally decouples sigma from `baseline_window` (see
#' `baseline_stats()`); defaults to NULL, i.e. sigma comes from `baseline_window` too.
run_toe_one <- function(seasonal_subset, baseline_window, params, snr_window = c(2015, 2024),
                         sigma_baseline_window = NULL) {
  years <- seasonal_subset$season_year
  values <- seasonal_subset$mean_temp_c

  sig <- lowess_signal(years, values, f = params$lowess_f)
  bs <- baseline_stats(years, values, baseline_window[1], baseline_window[2], sig$signal,
                        sigma_window = sigma_baseline_window)
  toe <- detect_toe(years, sig$signal, bs$mean, bs$sd,
                    params$threshold_sigma, params$min_persistence_years)
  permanent <- check_permanence(years, sig$signal,
                                bs$mean + params$threshold_sigma * bs$sd, toe)

  in_snr <- years >= snr_window[1] & years <= snr_window[2]
  recent_signal_mean <- mean(sig$signal[in_snr], na.rm = TRUE)
  snr <- (recent_signal_mean - bs$mean) / bs$sd

  toe_boot <- block_bootstrap_toe(
    years, values, sig$signal,
    baseline_window[1], baseline_window[2],
    params$threshold_sigma, params$min_persistence_years,
    params$bootstrap_block_years, params$bootstrap_n,
    seed = 20260424, sigma_window = sigma_baseline_window
  )
  toe_boot_clean <- toe_boot[!is.na(toe_boot)]

  ci <- if (length(toe_boot_clean) >= 50) {
    stats::quantile(toe_boot_clean, c(0.05, 0.95), na.rm = TRUE)
  } else {
    c(NA, NA)
  }

  list(
    toe_year = toe,
    ci_lower = unname(ci[1]),
    ci_upper = unname(ci[2]),
    snr = snr,
    baseline_mean = bs$mean,
    baseline_sd = bs$sd,
    permanent = permanent,
    n_bootstrap_emerged = length(toe_boot_clean)
  )
}

#' Run ToE for every series × season under one baseline.
run_toe_all <- function(seasonal_table, baseline_window, params, sigma_baseline_window = NULL) {
  combos <- seasonal_table %>%
    dplyr::distinct(.data$series_id, .data$season)

  purrr::pmap_dfr(combos, function(series_id, season) {
    sub <- seasonal_table %>%
      dplyr::filter(.data$series_id == !!series_id, .data$season == !!season) %>%
      dplyr::arrange(.data$season_year)
    res <- run_toe_one(sub, baseline_window, params, sigma_baseline_window = sigma_baseline_window)
    tibble::tibble(
      series_id = series_id,
      season = season,
      baseline_start = baseline_window[1],
      baseline_end = baseline_window[2],
      toe_year = res$toe_year,
      ci_lower = res$ci_lower,
      ci_upper = res$ci_upper,
      snr = res$snr,
      baseline_mean = res$baseline_mean,
      baseline_sd = res$baseline_sd,
      permanent = res$permanent,
      n_bootstrap_emerged = res$n_bootstrap_emerged
    )
  })
}

#' Run ToE across a sweep of baseline end-years, holding the start year fixed.
#' Tags each row with `baseline_end` so results can be plotted as a continuous
#' function of the baseline window's end-year (reviewer Stage 1, Task 5).
run_toe_sweep <- function(seasonal_table, start_year, end_years, params) {
  purrr::map_dfr(end_years, function(end_year) {
    run_toe_all(seasonal_table, c(start_year, end_year), params) %>%
      dplyr::mutate(baseline_end = end_year, .after = "season")
  })
}

#' Presentation table for Table 1 (manuscript): ToE with its bootstrap interval and
#' the share of bootstrap replicates in which emergence occurred by the end of the
#' record. Replicates that never emerge are dropped when the interval is computed
#' (see `run_toe_one()`), so the interval's upper limit is too early whenever more
#' than `100 - flag_below_pct`% of replicates are dropped - those rows are marked with
#' a dagger. 'n.e.' rows show only the lower bound (or "not estimable" if fewer than
#' 50 replicates emerged, in which case `ci_lower` is NA). Presentation only; the
#' analysis outputs are unchanged.
format_toe_table1 <- function(df, bootstrap_n, flag_below_pct = 95) {
  pct <- 100 * df$n_bootstrap_emerged / bootstrap_n
  dagger <- ifelse(pct < flag_below_pct, "†", "")
  ci_text <- dplyr::case_when(
    !is.na(df$toe_year) & !is.na(df$ci_lower) ~
      sprintf("%d–%d%s", as.integer(df$ci_lower), as.integer(df$ci_upper), dagger),
    is.na(df$toe_year) & !is.na(df$ci_lower) ~
      sprintf("≥%d (lower bound only)%s", as.integer(df$ci_lower), dagger),
    TRUE ~ paste0("not estimable", dagger)
  )
  tibble::tibble(
    series_id = df$series_id,
    season = df$season,
    toe_year = ifelse(is.na(df$toe_year), "n.e.", as.character(as.integer(df$toe_year))),
    ci_90 = ci_text,
    pct_emerged = sprintf("%.1f%%", pct),
    snr = sprintf("%.2f", df$snr),
    permanent = dplyr::case_when(is.na(df$permanent) ~ "—",
                                  df$permanent ~ "yes", TRUE ~ "no")
  )
}

write_toe_table1_display <- function(df, bootstrap_n, out_path) {
  dir.create(dirname(out_path), recursive = TRUE, showWarnings = FALSE)
  readr::write_csv(format_toe_table1(df, bootstrap_n), out_path)
  out_path
}

write_toe_results <- function(df, out_path) {
  dir.create(dirname(out_path), recursive = TRUE, showWarnings = FALSE)
  readr::write_csv(df, out_path)
  out_path
}
