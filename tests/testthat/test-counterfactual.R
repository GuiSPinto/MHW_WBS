library(testthat)
library(here)
source(here("R", "02_counterfactual.R"))

test_that("monthly_to_daily produces continuous daily series", {
  drv <- tibble::tibble(year = c(1950, 1950, 1950),
                        month = c(1, 2, 3),
                        value = c(0, 1, 2))
  out <- monthly_to_daily(drv, "1950-01-15", "1950-03-15")
  expect_equal(nrow(out), 60L)
  expect_equal(out$value[1], 0, tolerance = 0.05)
  expect_equal(out$value[nrow(out)], 2, tolerance = 0.05)
})

test_that("build_counterfactual subtracts gamma * (driver - baseline_mean)", {
  obs <- tibble::tibble(date = as.Date("2020-01-01") + 0:9,
                        temp_c = rep(10, 10))
  drv_daily <- tibble::tibble(date = obs$date, value = rep(2, 10))
  out <- build_counterfactual(obs, list(GMST = drv_daily),
                              gammas = list(GMST = 1.5),
                              baseline_means = list(GMST = 0))
  # T_cf = 10 - 1.5 * (2 - 0) = 7
  expect_true(all(out$temp_c_cf == 7))
})

test_that("month_to_season assigns the four meteorological seasons correctly", {
  dates <- as.Date(c("2020-01-15", "2020-04-15", "2020-07-15", "2020-10-15", "2020-12-15"))
  expect_equal(month_to_season(dates), c("DJF", "MAM", "JJA", "SON", "DJF"))
})

test_that("build_counterfactual_seasonal applies the season-specific gamma, not a single scalar", {
  obs <- tibble::tibble(date = as.Date(c("2020-01-15", "2020-07-15")),  # DJF, JJA
                        temp_c = c(10, 10))
  drv_daily <- tibble::tibble(date = obs$date, value = c(2, 2))
  out <- build_counterfactual_seasonal(
    obs, list(GMST = drv_daily),
    gammas = list(GMST = c(DJF = 1.5, MAM = 0, JJA = 0.5, SON = 0)),
    baseline_means = list(GMST = 0)
  )
  expect_equal(out$temp_c_cf[out$date == as.Date("2020-01-15")], 10 - 1.5 * 2)  # DJF gamma
  expect_equal(out$temp_c_cf[out$date == as.Date("2020-07-15")], 10 - 0.5 * 2)  # JJA gamma
})

test_that("count_mhw_days_simple detects ≥5-day exceedances", {
  temp <- c(rep(20, 3), rep(30, 5), rep(20, 5))
  base <- rep(20, 100)
  out <- count_mhw_days_simple(temp, NULL, NULL, base, pct = 90, min_days = 5)
  expect_equal(sum(out), 5L)
})
