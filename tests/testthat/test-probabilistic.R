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

test_that("decorrelation_block_length returns 1 for white noise", {
  set.seed(10)
  x <- rnorm(3000)
  expect_equal(decorrelation_block_length(x), 1L)
})

test_that("decorrelation_block_length returns a longer block for strongly autocorrelated data", {
  set.seed(11)
  n <- 3000
  x <- numeric(n)
  x[1] <- rnorm(1)
  for (i in 2:n) x[i] <- 0.95 * x[i - 1] + rnorm(1, sd = 0.3)  # AR(1), long memory
  bl <- decorrelation_block_length(x)
  expect_true(bl > 5)
})

test_that("block_resample preserves length and returns a permutation-like resample", {
  x <- 1:100
  out <- block_resample(x, block_size = 5)
  expect_equal(length(out), 100L)
  expect_true(all(out %in% x))
})

test_that("block bootstrap CIs are wider than IID CIs for autocorrelated daily data", {
  set.seed(12)
  n_ref <- 21 * 365; n_cur <- 15 * 365
  ar1 <- function(n, phi = 0.9, sd = 1, mean = 0) {
    x <- numeric(n); x[1] <- rnorm(1, mean, sd)
    for (i in 2:n) x[i] <- mean + phi * (x[i - 1] - mean) + rnorm(1, sd = sd * sqrt(1 - phi^2))
    x
  }
  ref <- tibble::tibble(date = seq(as.Date("1950-01-01"), by = "day", length.out = n_ref),
                        temp_c = ar1(n_ref, mean = 5))
  cur <- tibble::tibble(date = seq(as.Date("2010-01-01"), by = "day", length.out = n_cur),
                        temp_c = ar1(n_cur, mean = 6))
  df <- dplyr::bind_rows(ref, cur)

  res_block <- compute_pr_far_one(df, c(1950, 1970), c(2010, 2024), n_boot = 300)
  expect_true(res_block$block_length_ref > 1)

  # Force IID resampling for comparison, holding the point estimate mechanism identical.
  ref_t <- ref$temp_c; cur_t <- cur$temp_c
  set.seed(20260424)
  thr <- stats::quantile(ref_t, 0.9)
  pr_boot_iid <- replicate(300, {
    rb <- sample(ref_t, length(ref_t), replace = TRUE)
    cb <- sample(cur_t, length(cur_t), replace = TRUE)
    tb <- stats::quantile(rb, 0.9)
    mean(cb > tb) / mean(rb > tb)
  })
  ci_iid <- stats::quantile(pr_boot_iid, c(0.05, 0.95), na.rm = TRUE)
  width_iid <- ci_iid[2] - ci_iid[1]
  width_block <- res_block$pr_ci_upper - res_block$pr_ci_lower
  expect_true(width_block > width_iid)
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
