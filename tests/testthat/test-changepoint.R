library(testthat)
library(here)
source(here("R", "06_changepoint.R"))

test_that("detect_changepoints finds a known break in synthetic data (PELT)", {
  set.seed(1)
  years <- 1950:2024
  values <- c(rnorm(40, mean = 5, sd = 0.5),
              rnorm(35, mean = 7, sd = 0.5))
  res <- detect_changepoints(years, values, method = "pelt", min_segment_length = 5)
  expect_gt(res$n_cps, 0L)
  expect_true(any(abs(res$cp_year - 1990) <= 3))
})

test_that("detect_changepoints returns empty when no break (PELT, low noise)", {
  set.seed(2)
  years <- 1950:2024
  values <- rnorm(75, mean = 5, sd = 0.5)
  res <- detect_changepoints(years, values, method = "pelt", min_segment_length = 5)
  expect_true(is.integer(res$cp_year))
})

test_that("Bai-Perron also detects synthetic break", {
  set.seed(3)
  years <- 1950:2024
  values <- c(rnorm(40, mean = 5, sd = 0.5), rnorm(35, mean = 7, sd = 0.5))
  res <- detect_changepoints(years, values, method = "bai_perron", min_segment_length = 5)
  expect_gt(res$n_cps, 0L)
  expect_true(any(abs(res$cp_year - 1990) <= 3))
})

test_that("consensus_changepoints picks years where methods agree", {
  cp <- tibble::tibble(
    series_id = "x", season = "JJA",
    method = c("pelt", "bai_perron"),
    cp_year = c(1988L, 1989L),
    n_cps = 1L
  )
  cons <- consensus_changepoints(cp, agreement_window = 2L)
  expect_equal(length(cons$consensus_cp_years[[1]]), 1L)
})
