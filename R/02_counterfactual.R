library(tidyverse)
library(lubridate)

`%||%` <- function(a, b) if (is.null(a)) b else a

#' Interpolate a monthly driver index to daily resolution.
monthly_to_daily <- function(driver_df, start_date, end_date) {
  stopifnot(all(c("year", "month", "value") %in% names(driver_df)))
  driver_df <- driver_df |> dplyr::arrange(.data$year, .data$month) |>
    dplyr::mutate(date = lubridate::ymd(sprintf("%04d-%02d-15",
                                                 .data$year, .data$month)))
  daily <- tibble::tibble(date = seq(as.Date(start_date), as.Date(end_date), by = "day"))
  daily$value <- stats::approx(driver_df$date, driver_df$value,
                                xout = daily$date, rule = 2)$y
  daily
}

#' Build counterfactual daily temperature.
build_counterfactual <- function(obs_df, drivers, gammas, baseline_means) {
  stopifnot(all(names(gammas) %in% names(drivers)))
  out <- obs_df
  out$temp_c_cf <- out$temp_c
  for (drv in names(gammas)) {
    drv_daily <- drivers[[drv]]
    j <- dplyr::left_join(out[, c("date")], drv_daily, by = "date")
    drv_centred <- j$value
    out$temp_c_cf <- out$temp_c_cf - gammas[[drv]] * (drv_centred - baseline_means[[drv]])
  }
  out
}

#' Stripped-down MHW detection: ≥pct% of baseline, ≥min_days consecutive.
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
