library(testthat)
library(here)
source(here("R", "04_event_attribution.R"))

test_that("annual_e2 sums cumulative intensity by year", {
  events <- tibble::tibble(
    date_start = as.Date(c("2010-06-01", "2010-08-15", "2011-07-01")),
    intensity_cumulative = c(50, 30, 100)
  )
  out <- annual_e2(events)
  expect_equal(nrow(out), 2L)
  expect_equal(out$e2_cdays[out$year == 2010], 80)
  expect_equal(out$e2_cdays[out$year == 2011], 100)
})

test_that("haldane_anscombe correctly applies continuity correction", {
  expect_equal(haldane_anscombe(0, 10), 0.5 / 11)
  expect_equal(haldane_anscombe(5, 10), 5.5 / 11)
})

test_that("gam_deforce returns de-forced series", {
  set.seed(1)
  df <- tibble::tibble(year = 1980:2024,
                        e2_cdays = (1980:2024 - 1980) * 5 + rnorm(45, sd = 10))
  out <- gam_deforce(df, k = 8, early_period = c(1982, 2000))
  expect_true("e2_deforced" %in% names(out))
  expect_equal(nrow(out), nrow(df))
  early_def_mean <- mean(out$e2_deforced[out$year >= 1982 & out$year <= 2000])
  early_obs_mean <- mean(out$e2_cdays[out$year >= 1982 & out$year <= 2000])
  expect_equal(early_def_mean, early_obs_mean, tolerance = 5)
})

test_that("pr_far_e2_one returns PR > 1 when factual exceeds counterfactual", {
  df <- tibble::tibble(year = 2014:2024,
                        e2_cdays = c(100, 150, 200, 180, 220, 250, 300, 200, 180, 220, 240),
                        e2_deforced = c(50, 60, 70, 65, 75, 80, 90, 70, 60, 75, 80))
  res <- pr_far_e2_one(df, threshold = 100, factual_period = c(2014, 2024))
  expect_true(res$pr > 1)
  expect_true(res$far > 0)
})

test_that("gam_deforce reports an edf attribute no larger than k", {
  set.seed(2)
  df <- tibble::tibble(year = 1980:2024,
                        e2_cdays = (1980:2024 - 1980) * 5 + rnorm(45, sd = 10))
  out <- gam_deforce(df, k = 8, early_period = c(1982, 2000))
  edf <- attr(out, "edf")
  expect_true(is.numeric(edf))
  expect_true(edf > 0 && edf <= 8)
})

test_that("gam_deforce_variant supports gam/linear/monotone and all floor at zero", {
  set.seed(3)
  df <- tibble::tibble(year = 1980:2024,
                        e2_cdays = pmax(0, (1980:2024 - 1980) * 3 + rnorm(45, sd = 20)))
  for (m in c("gam", "linear", "monotone")) {
    out <- gam_deforce_variant(df, method = m, k = 6, early_period = c(1982, 2000))
    expect_true(all(out$e2_deforced >= 0), info = m)
    expect_true(is.numeric(attr(out, "edf")), info = m)
  }
  # a straight line has far less flexibility than an 8-knot smooth
  edf_linear <- attr(gam_deforce_variant(df, method = "linear", early_period = c(1982, 2000)), "edf")
  edf_gam <- attr(gam_deforce_variant(df, method = "gam", k = 8, early_period = c(1982, 2000)), "edf")
  expect_true(edf_linear < edf_gam)
})

test_that("run_gam_sensitivity_all returns one row per series per method with PR and edf", {
  set.seed(4)
  make_events <- function(n_years = 45, start = 1980) {
    yrs <- start + seq_len(n_years) - 1
    tibble::tibble(date_start = as.Date(sprintf("%d-06-01", yrs)),
                   intensity_cumulative = pmax(0, (yrs - start) * 4 + rnorm(n_years, sd = 15)))
  }
  events_per_series <- list(sd22_bottom = make_events(), sd22_surface = make_events())
  out <- run_gam_sensitivity_all(events_per_series, e2_threshold_main = 100,
                                 factual_period = c(2014, 2024), early_period = c(1982, 2000),
                                 k_grid = c(4, 8), n_boot = 50)
  expect_setequal(unique(out$method), c("gam_k4", "gam_k8", "linear", "monotone"))
  expect_setequal(unique(out$series_id), c("sd22_bottom", "sd22_surface"))
  expect_true(all(c("pr", "edf") %in% names(out)))
})
