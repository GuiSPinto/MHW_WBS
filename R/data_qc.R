library(tidyverse)
library(lubridate)

#' Range check: temperatures within physical bounds for Baltic Sea.
qc_range <- function(df, min_c, max_c) {
  vals <- df$temp_c[!is.na(df$temp_c)]
  out_of_range <- sum(vals < min_c | vals > max_c)
  tibble::tibble(
    check = "range",
    passed = out_of_range == 0L,
    value = out_of_range,
    threshold = sprintf("0 values outside [%s, %s] degC", min_c, max_c),
    message = sprintf("%d temperature values outside [%s, %s] degC",
                      out_of_range, min_c, max_c)
  )
}

#' Continuity check: maximum length of consecutive missing days.
qc_continuity <- function(df, max_consecutive_missing_days) {
  df <- dplyr::arrange(df, date)
  rl <- rle(is.na(df$temp_c))
  longest_gap <- if (any(rl$values)) max(rl$lengths[rl$values]) else 0L
  tibble::tibble(
    check = "continuity",
    passed = longest_gap <= max_consecutive_missing_days,
    value = longest_gap,
    threshold = sprintf("max gap <= %d days", max_consecutive_missing_days),
    message = sprintf("longest consecutive-missing gap = %d days", longest_gap)
  )
}

#' Coverage check: date range matches expected.
qc_coverage <- function(df, start_date, end_date) {
  expected_n <- as.integer(as.Date(end_date) - as.Date(start_date)) + 1L
  actual_n <- nrow(df)
  tibble::tibble(
    check = "coverage",
    passed = actual_n == expected_n,
    value = actual_n,
    threshold = sprintf("exactly %d daily rows", expected_n),
    message = sprintf("%d rows (expected %d)", actual_n, expected_n)
  )
}

#' Duplicate dates check.
qc_duplicates <- function(df) {
  n_dup <- sum(duplicated(df$date))
  tibble::tibble(
    check = "duplicates",
    passed = n_dup == 0L,
    value = n_dup,
    threshold = "0 duplicated dates",
    message = sprintf("%d duplicated dates", n_dup)
  )
}

#' Run all QC checks on a single canonical temperature series.
qc_temperature_series <- function(df, qc_config, date_range) {
  dplyr::bind_rows(
    qc_range(df, qc_config$temp_min_c, qc_config$temp_max_c),
    qc_continuity(df, qc_config$max_consecutive_missing_days),
    qc_coverage(df, date_range$start, date_range$end),
    qc_duplicates(df)
  )
}
