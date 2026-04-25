library(tidyverse)
library(lubridate)

#' Compute annual means from daily temperature data with completeness check.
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
