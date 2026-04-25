library(testthat)
library(here)
source(here("R", "03_probabilistic.R"))

test_that("compute_pr_far_one returns PR > 1 for warmer current period", {
  set.seed(1)
  ref <- tibble::tibble(date = seq(as.Date("1950-01-01"),
                                    as.Date("1970-12-31"), by = "day"),
                        temp_c = rnorm(7670, mean = 5, sd = 1))
  cur <- tibble::tibble(date = seq(as.Date("2010-01-01"),
                                    as.Date("2024-12-31"), by = "day"),
                        temp_c = rnorm(5479, mean = 7, sd = 1))
  df <- dplyr::bind_rows(ref, cur)
  res <- compute_pr_far_one(df, c(1950, 1970), c(2010, 2024), n_boot = 100)
  expect_true(res$pr > 1)
  expect_true(res$far > 0)
  expect_true(res$ks_pvalue < 0.05)
})

test_that("PR ≈ 1 for identical reference and current distributions", {
  set.seed(2)
  ref <- tibble::tibble(date = seq(as.Date("1950-01-01"),
                                    as.Date("1970-12-31"), by = "day"),
                        temp_c = rnorm(7670, mean = 5, sd = 1))
  cur <- tibble::tibble(date = seq(as.Date("2010-01-01"),
                                    as.Date("2024-12-31"), by = "day"),
                        temp_c = rnorm(5479, mean = 5, sd = 1))
  df <- dplyr::bind_rows(ref, cur)
  res <- compute_pr_far_one(df, c(1950, 1970), c(2010, 2024), n_boot = 100)
  expect_equal(res$pr, 1, tolerance = 0.5)
})
