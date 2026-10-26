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

test_that("baseline_stats sigma_window decouples sigma from the mu window", {
  years <- 1950:2024
  signal <- rep(5, 75)
  values <- signal
  values[years >= 1950 & years <= 1985] <- values[years >= 1950 & years <= 1985] +
    c(rep(-1, 18), rep(1, 18))       # sd = 1 within 1950-1985
  values[years >= 1986 & years <= 2010] <- values[years >= 1986 & years <= 2010] +
    c(rep(-3, 12), rep(3, 13))       # sd = 3 within 1986-2010

  bs_same   <- baseline_stats(years, values, 1950, 1985, signal)
  bs_decoup <- baseline_stats(years, values, 1950, 1985, signal, sigma_window = c(1986, 2010))

  expect_equal(bs_decoup$mean, bs_same$mean)  # mu unaffected by sigma_window
  expect_gt(bs_decoup$sd, bs_same$sd)          # sigma now reflects the noisier recent window
})

test_that("run_toe_one sigma_baseline_window changes sigma-derived outputs but not toe timing logic path", {
  set.seed(7)
  years <- 1950:2024
  noise <- rnorm(75, sd = 0.3)
  trend <- (years - 1950) * 0.04
  values <- 5 + trend + noise
  seasonal <- tibble::tibble(season_year = years, mean_temp_c = values)
  params <- list(lowess_f = 0.15, threshold_sigma = 2.0,
                 min_persistence_years = 5L,
                 bootstrap_block_years = 5L, bootstrap_n = 50L)
  res_same   <- run_toe_one(seasonal, c(1950, 1985), params)
  res_decoup <- run_toe_one(seasonal, c(1950, 1985), params, sigma_baseline_window = c(1986, 2010))
  expect_equal(res_decoup$baseline_mean, res_same$baseline_mean)
  expect_false(isTRUE(all.equal(res_decoup$baseline_sd, res_same$baseline_sd)))
})

test_that("check_permanence is TRUE when the signal never re-submerges", {
  years <- 1990:2024
  signal <- rep(5, length(years))
  expect_true(check_permanence(years, signal, threshold = 4, toe_year = 2000))
})

test_that("check_permanence is FALSE when the signal dips back below threshold after ToE", {
  years <- 1990:2024
  signal <- rep(5, length(years))
  signal[years %in% 2011:2015] <- 3  # re-submerges for a stretch after emergence
  expect_false(check_permanence(years, signal, threshold = 4, toe_year = 2000))
})

test_that("check_permanence is NA when never emerged", {
  expect_true(is.na(check_permanence(1990:2024, rep(1, 35), threshold = 4, toe_year = NA_integer_)))
})

test_that("run_toe_one reports permanent = FALSE for a signal that re-submerges", {
  years <- 1950:2024
  trend <- (years - 1950) * 0.04
  values <- 5 + trend
  values[years %in% 2011:2015] <- values[years %in% 2011:2015] - 3  # dip after emergence
  seasonal <- tibble::tibble(season_year = years, mean_temp_c = values)
  params <- list(lowess_f = 0.15, threshold_sigma = 2.0,
                 min_persistence_years = 5L,
                 bootstrap_block_years = 5L, bootstrap_n = 20L)
  res <- run_toe_one(seasonal, c(1950, 1985), params)
  expect_true(!is.na(res$toe_year))
  expect_false(res$permanent)
})

test_that("run_toe_sweep tags rows with the swept baseline_end and covers the full range", {
  set.seed(3)
  years <- 1950:2024
  noise <- rnorm(75, sd = 0.3)
  trend <- (years - 1950) * 0.04
  values <- 5 + trend + noise
  seasonal <- tibble::tibble(series_id = "s1", season = "JJA",
                             season_year = years, mean_temp_c = values)
  params <- list(lowess_f = 0.15, threshold_sigma = 2.0,
                 min_persistence_years = 5L,
                 bootstrap_block_years = 5L, bootstrap_n = 20L)
  out <- run_toe_sweep(seasonal, 1950, 1975:1977, params)
  expect_equal(sort(unique(out$baseline_end)), 1975:1977)
  expect_equal(nrow(out), 3L)
})

test_that("format_toe_table1 flags low-emergence intervals and shows n.e. rows with lower bound only", {
  df <- tibble::tibble(
    series_id = c("a", "a", "b", "b"), season = c("DJF", "JJA", "DJF", "JJA"),
    toe_year = c(2005L, 2018L, NA, NA),
    ci_lower = c(2001L, 2016L, 2002L, NA), ci_upper = c(2018L, 2020L, 2017L, NA),
    snr = c(3.2, 2.02, 1.92, 1.47),
    permanent = c(FALSE, TRUE, NA, NA),
    n_bootstrap_emerged = c(1000L, 499L, 660L, 12L)
  )
  out <- format_toe_table1(df, bootstrap_n = 1000)
  expect_equal(out$toe_year, c("2005", "2018", "n.e.", "n.e."))
  expect_equal(out$ci_90[1], "2001\u20132018")                 # fully emerged: no dagger
  expect_match(out$ci_90[2], "2016\u20132020\u2020")           # 49.9% emerged: dagger
  expect_equal(out$ci_90[3], "\u22652002 (lower bound only)\u2020")
  expect_equal(out$ci_90[4], "not estimable\u2020")
  expect_equal(out$pct_emerged, c("100.0%", "49.9%", "66.0%", "1.2%"))
  expect_equal(out$permanent, c("no", "yes", "\u2014", "\u2014"))
})
