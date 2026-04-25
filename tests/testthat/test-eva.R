library(testthat)
library(here)
source(here("R", "05_eva.R"))

test_that("fit_gev_stationary returns return-level table for synthetic GEV", {
  set.seed(1)
  vals <- evd::rgev(40, loc = 0, scale = 1, shape = 0)
  rl <- fit_gev_stationary(vals)
  expect_true(nrow(rl) > 0)
  expect_true(all(rl$return_period %in% c(10, 50, 100, 500, 1000)))
  expect_true(rl$return_level[rl$return_period == 1000] >
              rl$return_level[rl$return_period == 10])
})

test_that("fit_gev_nonstationary detects upward trend", {
  set.seed(2)
  yrs <- 1950:2024
  vals <- (yrs - 1950) * 0.05 + evd::rgev(75, loc = 0, scale = 1, shape = 0)
  res <- fit_gev_nonstationary(yrs, vals)
  expect_true(is.finite(res$mu_slope))
  expect_true(res$mu_slope > 0)
})

test_that("classify_record_shattering returns valid categories", {
  set.seed(3)
  d <- tibble::tibble(
    season_year = 1950:2024,
    annual_max_anom = (1950:2024 - 1950) * 0.05 + rnorm(75, sd = 0.5)
  )
  cl <- classify_record_shattering(d)
  expect_true(all(cl$classification %in%
                  c("normal", "elevated", "record_breaking", "record_shattering")))
})
