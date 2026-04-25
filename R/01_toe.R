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
baseline_stats <- function(years, values, baseline_start, baseline_end, signal = NULL) {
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
  list(
    mean = mean(signal[in_base], na.rm = TRUE),
    sd = stats::sd(residuals[in_base], na.rm = TRUE),
    n = sum(!is.na(residuals[in_base]))
  )
}

#' Detect ToE: first year where smoothed signal exceeds baseline_mean + sigma*baseline_sd
#' for at least min_persistence consecutive years.
detect_toe <- function(signal_years, signal_values,
                       baseline_mean, baseline_sd,
                       sigma = 2.0, min_persistence = 5L) {
  threshold <- baseline_mean + sigma * baseline_sd
  exceedance <- signal_values > threshold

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

#' Block bootstrap: resample residuals in blocks of `block_size` years.
block_bootstrap_toe <- function(years, values, signal,
                                baseline_start, baseline_end,
                                sigma, min_persistence, block_size, n_boot,
                                seed = NULL) {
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
    bs <- baseline_stats(years, boot_values, baseline_start, baseline_end, boot_signal)

    toe_samples[b] <- detect_toe(years, boot_signal, bs$mean, bs$sd,
                                  sigma, min_persistence) %||% NA_integer_
  }
  toe_samples
}

#' Run ToE for one series-season-baseline combination.
run_toe_one <- function(seasonal_subset, baseline_window, params, snr_window = c(2015, 2024)) {
  years <- seasonal_subset$season_year
  values <- seasonal_subset$mean_temp_c

  sig <- lowess_signal(years, values, f = params$lowess_f)
  bs <- baseline_stats(years, values, baseline_window[1], baseline_window[2], sig$signal)
  toe <- detect_toe(years, sig$signal, bs$mean, bs$sd,
                    params$threshold_sigma, params$min_persistence_years)

  in_snr <- years >= snr_window[1] & years <= snr_window[2]
  recent_signal_mean <- mean(sig$signal[in_snr], na.rm = TRUE)
  snr <- (recent_signal_mean - bs$mean) / bs$sd

  toe_boot <- block_bootstrap_toe(
    years, values, sig$signal,
    baseline_window[1], baseline_window[2],
    params$threshold_sigma, params$min_persistence_years,
    params$bootstrap_block_years, params$bootstrap_n,
    seed = 20260424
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
    n_bootstrap_emerged = length(toe_boot_clean)
  )
}

#' Run ToE for every series × season under one baseline.
run_toe_all <- function(seasonal_table, baseline_window, params) {
  combos <- seasonal_table %>%
    dplyr::distinct(.data$series_id, .data$season)

  purrr::pmap_dfr(combos, function(series_id, season) {
    sub <- seasonal_table %>%
      dplyr::filter(.data$series_id == !!series_id, .data$season == !!season) %>%
      dplyr::arrange(.data$season_year)
    res <- run_toe_one(sub, baseline_window, params)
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
      n_bootstrap_emerged = res$n_bootstrap_emerged
    )
  })
}

write_toe_results <- function(df, out_path) {
  dir.create(dirname(out_path), recursive = TRUE, showWarnings = FALSE)
  readr::write_csv(df, out_path)
  out_path
}
