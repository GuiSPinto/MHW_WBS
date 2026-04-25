library(testthat)
library(tidyverse)
library(here)

source(here("R", "data_qc.R"))

test_that("qc_range catches out-of-range values", {
  df <- tibble::tibble(temp_c = c(1.0, 35.0, -5.0, 10.0))
  res <- qc_range(df, -2, 30)
  expect_false(res$passed)
  expect_equal(res$value, 2)
})

test_that("qc_range passes when all values in range", {
  df <- tibble::tibble(temp_c = c(1.0, 5.0, 10.0))
  res <- qc_range(df, -2, 30)
  expect_true(res$passed)
  expect_equal(res$value, 0)
})

test_that("qc_continuity reports longest missing gap", {
  df <- tibble::tibble(
    date = as.Date("1950-01-01") + 0:9,
    temp_c = c(1, NA, NA, NA, 2, 3, NA, NA, 4, 5)
  )
  res <- qc_continuity(df, max_consecutive_missing_days = 2)
  expect_equal(res$value, 3L)
  expect_false(res$passed)
})

test_that("qc_continuity passes when no gaps", {
  df <- tibble::tibble(date = as.Date("1950-01-01") + 0:4, temp_c = 1:5)
  res <- qc_continuity(df, max_consecutive_missing_days = 0)
  expect_true(res$passed)
  expect_equal(res$value, 0L)
})

test_that("qc_coverage checks row count matches expected day count", {
  df <- tibble::tibble(date = as.Date("1950-01-01") + 0:4, temp_c = 1:5)
  res <- qc_coverage(df, "1950-01-01", "1950-01-05")
  expect_true(res$passed)
})

test_that("qc_duplicates catches repeated dates", {
  df <- tibble::tibble(date = as.Date(c("1950-01-01", "1950-01-01", "1950-01-02")))
  res <- qc_duplicates(df)
  expect_false(res$passed)
  expect_equal(res$value, 1L)
})

test_that("qc_temperature_series returns one row per check", {
  df <- tibble::tibble(date = as.Date("1950-01-01") + 0:4, temp_c = c(1, 2, NA, 4, 5))
  qc_cfg <- list(temp_min_c = -2, temp_max_c = 30, max_consecutive_missing_days = 30)
  date_rng <- list(start = "1950-01-01", end = "1950-01-05")
  res <- qc_temperature_series(df, qc_cfg, date_rng)
  expect_equal(nrow(res), 4L)
  expect_setequal(res$check, c("range", "continuity", "coverage", "duplicates"))
})
