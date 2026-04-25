library(tidyverse)
library(lubridate)

#' Map calendar month → meteorological season label.
#' DJF includes December assigned to the FOLLOWING year (per spec §4.1).
month_to_season <- function(m) {
  dplyr::case_when(
    m %in% c(12, 1, 2) ~ "DJF",
    m %in% c(3, 4, 5)  ~ "MAM",
    m %in% c(6, 7, 8)  ~ "JJA",
    m %in% c(9, 10, 11) ~ "SON",
    TRUE ~ NA_character_
  )
}

#' Assign the season-year (DJF December → next year).
season_year <- function(date) {
  y <- lubridate::year(date)
  m <- lubridate::month(date)
  ifelse(m == 12L, y + 1L, y)
}

#' Calendar-day length of a season for a given (season, year).
#' DJF length depends on Feb leap-year status; others are fixed.
season_length_days <- function(season, year) {
  feb_days <- ifelse(lubridate::leap_year(year), 29L, 28L)
  dplyr::case_when(
    season == "DJF" ~ as.integer(31 + 31 + feb_days),  # Dec(prev yr) + Jan + Feb
    season == "MAM" ~ 92L,
    season == "JJA" ~ 92L,
    season == "SON" ~ 91L,
    TRUE ~ NA_integer_
  )
}

#' Compute seasonal means from daily data with completeness check.
#' Completeness is `n non-NA days / expected calendar days for that season-year`.
seasonal_means <- function(df, min_completeness = 0.60) {
  stopifnot(all(c("date", "temp_c") %in% names(df)))

  df %>%
    dplyr::mutate(
      season = month_to_season(lubridate::month(.data$date)),
      season_year = season_year(.data$date)
    ) %>%
    dplyr::group_by(.data$season_year, .data$season) %>%
    dplyr::summarise(
      mean_temp_c = mean(.data$temp_c, na.rm = TRUE),
      n_obs = sum(!is.na(.data$temp_c)),
      .groups = "drop"
    ) %>%
    dplyr::mutate(
      expected_days = season_length_days(.data$season, .data$season_year),
      completeness = n_obs / expected_days
    ) %>%
    dplyr::filter(.data$completeness >= !!min_completeness) %>%
    dplyr::transmute(
      season_year = as.integer(.data$season_year),
      season = .data$season,
      mean_temp_c = .data$mean_temp_c,
      n_days = as.integer(.data$n_obs),
      completeness = .data$completeness
    ) %>%
    dplyr::arrange(.data$season_year, .data$season)
}

#' Write a multi-series seasonal means table.
write_seasonal_means <- function(series_list, out_path) {
  out <- dplyr::bind_rows(series_list, .id = "series_id")
  dir.create(dirname(out_path), recursive = TRUE, showWarnings = FALSE)
  readr::write_csv(out, out_path)
  out_path
}
