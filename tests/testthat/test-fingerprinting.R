library(testthat)
library(here)
source(here("R", "02_fingerprinting.R"))

test_that("tls_slope recovers known slope from synthetic clean data", {
  set.seed(1)
  x <- 1:100
  y <- 2 * x + rnorm(100, sd = 0.1)
  expect_equal(tls_slope(x, y), 2, tolerance = 0.05)
})

test_that("tls_with_ci returns finite CI", {
  set.seed(2)
  x <- 1:75; y <- 1.5 * x + rnorm(75, sd = 1)
  res <- tls_with_ci(x, y, block_len = 4, n_boot = 200)
  expect_true(is.finite(res$beta))
  expect_true(is.finite(res$ci_lower))
  expect_true(is.finite(res$ci_upper))
})

test_that("proxy_of detects warming signal in synthetic ramp", {
  set.seed(3)
  yr <- 1950:2024
  vals <- 5 + (yr - 1950) * 0.03 + rnorm(75, sd = 0.4)
  res <- proxy_of(yr, vals, n_boot = 200)
  expect_true(res$detected)
  expect_true(res$beta > 0)
})

test_that("dlm_one_driver returns finite gamma for synthetic GMST → T link", {
  set.seed(4)
  n <- 75
  gmst <- cumsum(rnorm(n, mean = 0.01, sd = 0.05))
  y <- 5 + 1.8 * gmst + rnorm(n, sd = 0.2)
  res <- dlm_one_driver(y, gmst)
  expect_true(is.finite(res$gamma))
  expect_true(res$gamma > 0)
})

test_that("run_dlm_all returns one row per (series × driver)", {
  set.seed(5)
  annual <- tibble::tibble(
    series_id = rep(c("a", "b"), each = 30),
    year = rep(1990:2019, 2),
    mean_temp_c = rnorm(60)
  )
  drivers <- list(
    GMST = tibble::tibble(year = 1990:2019, value = rnorm(30)),
    NAO  = tibble::tibble(year = 1990:2019, value = rnorm(30))
  )
  out <- run_dlm_all(annual, drivers)
  expect_equal(nrow(out), 4L)
  expect_setequal(out$driver, c("GMST", "NAO"))
})
