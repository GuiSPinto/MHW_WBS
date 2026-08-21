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

test_that("mhw_pre_post_toe reports median and IQR alongside the mean, robust to a right skew", {
  # A few long events should move the mean but not the median much.
  events <- tibble::tibble(
    date_start = as.Date(c("1990-01-01", "1991-01-01", "1992-01-01", "1993-01-01", "1994-01-01",
                           "2010-01-01", "2010-06-01", "2015-01-01", "2015-06-01", "2016-01-01")),
    duration = c(5, 6, 5, 6, 5,           # pre: tight cluster around 5-6
                6, 7, 6, 200, 7),          # post: mostly ~6-7, one 200-day outlier
    intensity_max = rep(2, 10), intensity_mean = rep(1.5, 10), intensity_cumulative = rep(10, 10)
  )
  out <- mhw_pre_post_toe(events, toe_year_per_series = 2000)
  pre  <- out |> dplyr::filter(period == "pre")
  post <- out |> dplyr::filter(period == "post")
  expect_equal(pre$median_duration_days, 5)
  expect_true(post$mean_duration_days > post$median_duration_days)  # outlier pulls mean above median
  expect_equal(post$median_duration_days, 7)  # sorted 6,6,7,7,200 -> middle value
  expect_true(post$duration_q75 - post$duration_q25 > 0)
})

test_that("run_mhw_attribution_all reports median duration change alongside the mean", {
  events_per_series <- list(
    s1 = tibble::tibble(
      date_start = as.Date(c("1990-01-01", "1995-01-01", "2010-01-01", "2015-01-01")),
      date_end   = as.Date(c("1990-01-10", "1995-01-10", "2010-01-20", "2015-02-01")),
      duration = c(9, 9, 19, 27),
      intensity_max = c(2, 2, 3, 4), intensity_mean = c(1.5, 1.5, 2.5, 3),
      intensity_cumulative = c(15, 15, 40, 80)
    )
  )
  toe_table <- tibble::tibble(series_id = "s1", toe_year = 2000)
  out <- run_mhw_attribution_all(events_per_series, toe_table)
  expect_true(all(c("median_duration_pre", "median_duration_post",
                    "median_duration_change_pct", "duration_iqr_pre", "duration_iqr_post") %in% names(out)))
  expect_true(is.finite(out$median_duration_change_pct))
})
