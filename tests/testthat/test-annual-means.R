library(testthat)
library(here)
source(here("R", "annual_means.R"))

test_that("annual_means computes correct mean for synthetic series", {
  df <- tibble::tibble(
    date = seq(as.Date("1950-01-01"), as.Date("1950-12-31"), by = "day"),
    temp_c = 10
  )
  out <- annual_means(df)
  expect_equal(nrow(out), 1L)
  expect_equal(out$year, 1950L)
  expect_equal(out$mean_temp_c, 10)
})

test_that("annual_means drops years below completeness threshold", {
  df <- tibble::tibble(
    date = seq(as.Date("1950-01-01"), as.Date("1950-04-30"), by = "day"),
    temp_c = 10
  )
  out <- annual_means(df, min_completeness = 0.82)
  expect_equal(nrow(out), 0L)
})

test_that("annual_driver collapses monthly to annual", {
  df <- tibble::tibble(
    year = rep(1950:1951, each = 12),
    month = rep(1:12, 2),
    value = c(rep(1, 12), rep(2, 12))
  )
  out <- annual_driver(df)
  expect_equal(nrow(out), 2L)
  expect_equal(out$value, c(1, 2))
})
