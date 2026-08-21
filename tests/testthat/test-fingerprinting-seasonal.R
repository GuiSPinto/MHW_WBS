library(testthat)
library(here)
source(here("R", "02_fingerprinting.R"))
source(here("R", "02_fingerprinting_seasonal.R"))

test_that("seasonal_driver_means produces 4 seasons per year with DJF rolling", {
  drv <- tibble::tibble(
    year = rep(2000:2001, each = 12),
    month = rep(1:12, 2),
    value = 1:24
  )
  out <- seasonal_driver_means(drv)
  expect_true("DJF" %in% out$season)
  expect_true("MAM" %in% out$season)
  # Dec 2000 (value 12) goes into DJF 2001; DJF 2001 should have Jan/Feb/Dec from 2001 data
  djf_2001 <- out |> dplyr::filter(season_year == 2001, season == "DJF")
  expect_equal(djf_2001$value, mean(c(13, 14, 12)))  # Jan 2001 (13), Feb 2001 (14), Dec 2000 (12)
})

test_that("apply_lag shifts season_year by k", {
  d <- tibble::tibble(season_year = 2000:2010, season = "JJA", value = 1:11)
  out <- apply_lag(d, 2L)
  expect_equal(out$season_year, 2002:2012)
  expect_equal(out$value, 1:11)
})

test_that("fit_dlm_with_lag_search picks best lag in synthetic case", {
  set.seed(7)
  yrs <- 1950:2024
  driver <- rnorm(75, mean = 0, sd = 1)
  # Y depends on driver lagged by 2 years
  y <- 5 + 1.2 * c(rep(0, 2), driver[1:73]) + rnorm(75, sd = 0.3)
  y_df <- tibble::tibble(season_year = yrs, mean_temp_c = y)
  x_df <- tibble::tibble(season_year = yrs, season = "JJA", value = driver)
  res <- fit_dlm_with_lag_search(y_df, x_df, 0:5)
  expect_true(res$best_lag >= 1L && res$best_lag <= 3L)
  expect_true(res$gamma > 0)
  expect_true(is.finite(res$q_over_h))
})

test_that("run_dlm_seasonal_fixed_lag uses the specified lag, not a searched one", {
  set.seed(8)
  yrs <- 1950:2024
  seasonal_temp <- tibble::tibble(
    series_id = "s1", season = "JJA", season_year = yrs,
    mean_temp_c = 5 + rnorm(75, sd = 0.5)
  )
  seasonal_drivers <- list(NAO = tibble::tibble(season_year = yrs, season = "JJA", value = rnorm(75)))
  out <- run_dlm_seasonal_fixed_lag(seasonal_temp, seasonal_drivers, fixed_lags = list(NAO = 1))
  jja_row <- out |> dplyr::filter(series_id == "s1", season == "JJA")
  expect_equal(nrow(jja_row), 1L)
  expect_equal(jja_row$fixed_lag, 1L)
  expect_true(is.finite(jja_row$gamma))
})
