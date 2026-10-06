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

test_that("classify_record_shattering's upper_ci bound is strictly above the point estimate and records its CI method", {
  set.seed(30)
  d <- tibble::tibble(
    season_year = 1950:2024,
    annual_max_anom = (1950:2024 - 1950) * 0.05 + rnorm(75, sd = 0.5)
  )
  cl <- classify_record_shattering(d, classify_bound = "upper_ci")
  expect_true(all(cl$rl_rs >= cl$rl_rs_point_estimate))
  # regression test for the extRemes::ci() namespace bug: it must actually
  # resolve to a real CI method, not silently fall back to the point estimate
  expect_true(all(cl$rl_rs_ci_method %in% c("proflik", "normal")))
  expect_true(any(cl$rl_rs > cl$rl_rs_point_estimate))
})

test_that("gev_shape_ci returns a finite shape and CI for a well-behaved fit", {
  set.seed(31)
  vals <- evd::rgev(60, loc = 5, scale = 1, shape = 0)
  fit <- extRemes::fevd(vals, type = "GEV")
  res <- gev_shape_ci(fit)
  expect_true(is.finite(res$shape))
  expect_true(is.finite(res$ci_lower) && is.finite(res$ci_upper))
  expect_true(res$ci_lower <= res$shape && res$shape <= res$ci_upper)
  expect_true(res$method %in% c("proflik", "normal"))
})

test_that("fit_gev_stationary attaches shape/CI/fit attributes and flags extrapolated return periods", {
  set.seed(32)
  vals <- evd::rgev(60, loc = 5, scale = 1, shape = 0)
  rl <- fit_gev_stationary(vals, return_periods = c(10, 100, 1000))
  expect_true(is.finite(attr(rl, "shape")))
  expect_equal(attr(rl, "n_maxima"), 60L)
  expect_equal(rl$extrapolated, c(FALSE, TRUE, TRUE))  # 100, 1000 > n_maxima = 60
})

test_that("fit_gev_pooled_shape fits one shape across seasons with season-varying location/scale", {
  set.seed(33)
  combined <- data.frame(
    season = rep(c("DJF", "MAM", "JJA", "SON"), each = 40),
    annual_max_anom = c(evd::rgev(40, 5, 1, 0), evd::rgev(40, 3, 0.8, 0),
                        evd::rgev(40, 8, 1.5, 0), evd::rgev(40, 4, 1, 0))
  )
  fit <- fit_gev_pooled_shape(combined)
  expect_false(is.null(fit))
  expect_true(is.finite(unname(fit$results$par["shape"])))
})

test_that("gev_plotting_positions returns sorted values with increasing empirical return periods", {
  vals <- c(3, 1, 4, 1.5, 9, 2.6)
  out <- gev_plotting_positions(vals)
  expect_equal(out$annual_max_anom, sort(vals))
  expect_true(all(diff(out$empirical_return_period) > 0))
  expect_true(all(out$empirical_return_period > 1))
})

test_that("fit_gev_stationary reports a return-level CI that brackets the point estimate", {
  set.seed(35)
  vals <- evd::rgev(60, loc = 5, scale = 1, shape = 0)
  rl <- fit_gev_stationary(vals, return_periods = c(10, 50))
  expect_true(all(rl$ci_lower <= rl$return_level))
  expect_true(all(rl$ci_upper >= rl$return_level))
  expect_true(all(rl$ci_method %in% c("proflik", "normal")))
})

test_that("run_eva_all returns plotting_positions alongside return_levels", {
  set.seed(36)
  make_series <- function() {
    dates <- seq(as.Date("1950-01-01"), as.Date("2024-12-31"), by = "day")
    tibble::tibble(date = dates, temp_c = 10 + 5 * sin(2 * pi * lubridate::yday(dates) / 365) +
                    0.01 * (lubridate::year(dates) - 1950) + rnorm(length(dates), sd = 1))
  }
  series_data <- list(s1 = make_series())
  out <- run_eva_all(series_data, baseline_period = c(1950, 1985))
  expect_true(nrow(out$plotting_positions) > 0)
  expect_true(all(c("series_id", "season", "annual_max_anom", "empirical_return_period") %in%
                  names(out$plotting_positions)))
})

test_that("fit_gev_nonstationary reports convergence codes and restart count", {
  set.seed(34)
  yrs <- 1950:2024
  vals <- (yrs - 1950) * 0.05 + evd::rgev(75, loc = 0, scale = 1, shape = 0)
  res <- fit_gev_nonstationary(yrs, vals)
  expect_true(res$convergence_stat %in% c(0, 1))
  expect_true(res$convergence_ns %in% c(0, 1))
  expect_true(is.numeric(res$n_restarts_improved))
})

test_that("fit_gev_nonstationary AIC and LRT come from the same fits (AIC_ns = AIC_stat + 2 - D)", {
  set.seed(41)
  yrs <- 1950:2024
  vals <- (yrs - 1950) * 0.03 + evd::rgev(75, loc = 0, scale = 1, shape = 0.05)
  res <- fit_gev_nonstationary(yrs, vals)
  # nested, one extra parameter -> the identity must hold exactly
  expect_equal(res$df_ns - res$df_stat, 1)
  expect_equal(res$aic_ns, res$aic_stat + 2 - res$lrt_stat, tolerance = 1e-8)
  # nested model can't fit worse (up to optimiser tolerance), so D >= 0, dAIC <= 2
  expect_gte(res$lrt_stat, -1e-6)
  expect_lte(res$aic_ns - res$aic_stat, 2 + 1e-6)
  # reported P-value equals the chi-square tail of the same D
  expect_equal(res$p_lrt, stats::pchisq(max(res$lrt_stat, 0), 1, lower.tail = FALSE),
               tolerance = 1e-4)
})

test_that("fit_gev_nonstationary AIC uses +2*nllh (fevd stores NEGATIVE log-likelihood)", {
  set.seed(42)
  yrs <- 1950:2024
  vals <- evd::rgev(75, loc = 1, scale = 0.5, shape = 0.1)
  res <- fit_gev_nonstationary(yrs, vals)
  p <- res$fit_stat$results$par
  true_ll <- sum(extRemes::devd(vals, loc = p["location"], scale = p["scale"],
                                shape = p["shape"], log = TRUE))
  expect_equal(res$aic_stat, -2 * true_ll + 2 * 3, tolerance = 1e-6)
})

test_that("fit_gev_nonstationary with a strong trend favours the trend model on both AIC and LRT", {
  set.seed(43)
  yrs <- 1950:2024
  vals <- (yrs - 1950) * 0.08 + evd::rgev(75, loc = 0, scale = 1, shape = 0)
  res <- fit_gev_nonstationary(yrs, vals)
  expect_lt(res$p_lrt, 0.05)
  expect_lt(res$aic_ns, res$aic_stat)
})
