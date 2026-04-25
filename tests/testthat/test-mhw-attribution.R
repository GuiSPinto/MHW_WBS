library(testthat)
library(here)
source(here("R", "03_mhw_attribution.R"))

test_that("compute_mhw_far returns RR > 1 when post period has more events", {
  pre_post <- tibble::tibble(
    period = c("pre", "post"),
    n_events = c(5, 20)
  )
  res <- compute_mhw_far(pre_post, n_years_pre = 50, n_years_post = 20)
  expect_true(res$rr > 1)
  expect_true(res$far > 0)
})

test_that("mhw_pre_post_toe partitions events correctly by year", {
  events <- tibble::tibble(
    date_start = as.Date(c("1990-01-01", "2010-01-01", "2015-01-01")),
    date_end   = as.Date(c("1990-01-10", "2010-01-15", "2015-01-20")),
    duration = c(10, 15, 20),
    intensity_max = c(2, 3, 4),
    intensity_mean = c(1.5, 2.5, 3.5),
    intensity_cumulative = c(15, 37.5, 70)
  )
  out <- mhw_pre_post_toe(events, toe_year_per_series = 2005)
  expect_equal(out$n_events[out$period == "pre"], 1L)
  expect_equal(out$n_events[out$period == "post"], 2L)
})

test_that("compute_mhw_far returns NA when one period empty", {
  pre_post <- tibble::tibble(period = "post", n_events = 5)
  res <- compute_mhw_far(pre_post, n_years_pre = 50, n_years_post = 20)
  expect_true(is.na(res$rr))
})
