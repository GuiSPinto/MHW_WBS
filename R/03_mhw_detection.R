library(tidyverse)
library(lubridate)
library(heatwaveR)

#' Detect MHW events using Hobday et al. (2016, 2018) hierarchical definition.
detect_mhw_events <- function(df, climatology_period, threshold_pct = 90,
                              min_duration_days = 5, climatology_window_days = 11) {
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
