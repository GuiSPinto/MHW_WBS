library(tidyverse)
library(lubridate)
library(here)
library(yaml)

# --- Temperature series ----------------------------------------------------
#
# Source schema (consolidated_optimal_fingerprinting_temperature/
#                 mhw_temp_climate_att_analysis_daily.csv):
#   - Semicolon-delimited
#   - Comma decimal separator (European format)
#   - Wide format with one row per day:
#       t (Date), month (int), year (int),
#       sd22_bottom, sd22_surface, sd24_bottom, sd24_surface (each a temperature)

CANONICAL_TEMP_COLS <- c("date", "temp_c")

#' Build the wide-column key for a (subdivision, depth) combination.
#' Used to select the right column from the wide source CSV.
series_column_key <- function(subdivision, depth) {
  sprintf("sd%d_%s", as.integer(subdivision), tolower(depth))
}

#' Load a single canonical temperature series from the authoritative source CSV.
#'
#' Reads the wide-format source, selects the column for the requested
#' (subdivision, depth), and returns a long-format tibble.
load_temperature_series <- function(source_path, subdivision, depth) {
  raw <- readr::read_delim(
    source_path,
    delim = ";",
    locale = readr::locale(decimal_mark = ","),
    show_col_types = FALSE
  )

  col_key <- series_column_key(subdivision, depth)
  if (!col_key %in% names(raw)) {
    stop(sprintf("Column '%s' not found in source. Available: %s",
                 col_key, paste(names(raw), collapse = ", ")))
  }

  out <- tibble::tibble(
    date = lubridate::ymd(raw[["t"]]),
    temp_c = as.double(raw[[col_key]])
  ) |>
    dplyr::arrange(date)

  stopifnot(all(CANONICAL_TEMP_COLS %in% names(out)))
  out
}

#' Pad a temperature series to daily continuity over a date range.
pad_to_continuous_daily <- function(df, start_date, end_date) {
  full <- tibble::tibble(date = seq(as.Date(start_date), as.Date(end_date), by = "day"))
  dplyr::left_join(full, df, by = "date")
}

#' Write canonical temperature series CSV.
write_canonical_temp <- function(df, out_path) {
  stopifnot(all(CANONICAL_TEMP_COLS %in% names(df)))
  dir.create(dirname(out_path), recursive = TRUE, showWarnings = FALSE)
  readr::write_csv(df, out_path)
  out_path
}

# --- Driver indices --------------------------------------------------------
#
# Source schema (consolidated_optimal_fingerprinting_temperature/
#                 ClimateDrivers_GMST_AMO_NAO_1950_2024_long_CLEAN.csv):
#   - Comma-delimited
#   - Wide format with one row per (year, month):
#       Year, Month (3-letter string), Anomaly (= GMST), MonthNum (1-12),
#       Date (mid-month), AMO, NAO

CANONICAL_DRIVER_COLS <- c("year", "month", "value")

#' Map driver name to source column.
driver_source_column <- function(driver_name) {
  switch(toupper(driver_name),
         GMST = "Anomaly",
         AMO  = "AMO",
         NAO  = "NAO",
         stop(sprintf("Unknown driver: %s. Expected one of GMST, AMO, NAO.", driver_name)))
}

#' Load a single driver index from the wide-format CLEAN source.
load_driver_index <- function(source_path, driver_name) {
  raw <- readr::read_csv(source_path, show_col_types = FALSE)
  col <- driver_source_column(driver_name)

  if (!col %in% names(raw)) {
    stop(sprintf("Driver column '%s' not found in source. Available: %s",
                 col, paste(names(raw), collapse = ", ")))
  }

  out <- tibble::tibble(
    year = as.integer(raw[["Year"]]),
    month = as.integer(raw[["MonthNum"]]),
    value = as.double(raw[[col]])
  ) |>
    dplyr::arrange(year, month)

  stopifnot(all(CANONICAL_DRIVER_COLS %in% names(out)))
  out
}

#' Write canonical driver CSV.
write_canonical_driver <- function(df, out_path) {
  stopifnot(all(CANONICAL_DRIVER_COLS %in% names(df)))
  dir.create(dirname(out_path), recursive = TRUE, showWarnings = FALSE)
  readr::write_csv(df, out_path)
  out_path
}
