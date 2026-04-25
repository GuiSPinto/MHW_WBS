library(testthat)
library(tidyverse)
library(here)

source(here("R", "00_data_prep.R"))

test_that("CANONICAL_TEMP_COLS are exactly date and temp_c", {
  expect_equal(CANONICAL_TEMP_COLS, c("date", "temp_c"))
})

test_that("pad_to_continuous_daily produces no gaps", {
  partial <- tibble::tibble(
    date = as.Date(c("1950-01-01", "1950-01-03", "1950-01-05")),
    temp_c = c(2.1, NA, 2.5)
  )
  padded <- pad_to_continuous_daily(partial, "1950-01-01", "1950-01-05")
  expect_equal(nrow(padded), 5L)
  expect_equal(diff(padded$date), structure(rep(1, 4), units = "days", class = "difftime"))
  expect_true(is.na(padded$temp_c[2]))
  expect_true(is.na(padded$temp_c[4]))
})

test_that("write_canonical_temp rejects wrong schema", {
  bad <- tibble::tibble(date = Sys.Date(), temperature = 1.0)
  expect_error(
    write_canonical_temp(bad, tempfile(fileext = ".csv")),
    "CANONICAL_TEMP_COLS"
  )
})

test_that("CANONICAL_DRIVER_COLS are exactly year, month, value", {
  expect_equal(CANONICAL_DRIVER_COLS, c("year", "month", "value"))
})

test_that("write_canonical_driver rejects wrong schema", {
  bad <- tibble::tibble(year = 2020, mon = 1, val = 0.5)
  expect_error(
    write_canonical_driver(bad, tempfile(fileext = ".csv")),
    "CANONICAL_DRIVER_COLS"
  )
})
