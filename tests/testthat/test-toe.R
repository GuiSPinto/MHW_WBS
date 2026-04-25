library(testthat)
library(here)
source(here("R", "01_toe.R"))

test_that("detect_toe returns NA when signal never exceeds threshold", {
  expect_true(is.na(detect_toe(1950:2024,
                                rep(0.0, 75),
                                baseline_mean = 0,
                                baseline_sd = 1,
                                sigma = 2,
                                min_persistence = 5)))
})

test_that("detect_toe identifies known emergence in synthetic ramp", {
  years <- 1950:2024
  signal <- (years - 1950) * 0.05
  toe <- detect_toe(years, signal, baseline_mean = 0, baseline_sd = 1,
                    sigma = 2, min_persistence = 5)
  # signal > 2 first when (year - 1950) * 0.05 > 2 → year > 1990 → year = 1991
  expect_equal(toe, 1991L)
})

test_that("baseline_stats restricts to baseline window", {
  bs <- baseline_stats(1950:2024, c(rep(5, 36), rep(7, 39)), 1950, 1985)
  expect_equal(bs$mean, 5)
  expect_equal(bs$n, 36L)
})

test_that("lowess_signal returns smoothed series of correct length", {
  out <- lowess_signal(1:100, rnorm(100), f = 0.2)
  expect_equal(nrow(out), 100L)
  expect_equal(out$year, 1:100)
})

test_that("run_toe_one on synthetic warming series returns plausible ToE", {
  set.seed(42)
  years <- 1950:2024
  noise <- rnorm(75, sd = 0.3)
  trend <- (years - 1950) * 0.04
  values <- 5 + trend + noise
  seasonal <- tibble::tibble(season_year = years, mean_temp_c = values)
  params <- list(lowess_f = 0.15, threshold_sigma = 2.0,
                 min_persistence_years = 5L,
                 bootstrap_block_years = 5L, bootstrap_n = 100L)
  res <- run_toe_one(seasonal, c(1950, 1985), params)
  expect_true(!is.na(res$toe_year))
  expect_true(res$toe_year > 1985 && res$toe_year < 2024)
  expect_true(res$snr > 1)
})
