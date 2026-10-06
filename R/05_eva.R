library(tidyverse)
library(lubridate)
library(extRemes)

#' Extract a GEV fit's shape parameter (xi) and its confidence interval
#' (reviewer Stage 2, 2.3). Tries profile likelihood first - more reliable
#' than the normal approximation when xi is poorly constrained or near a
#' boundary, which is exactly the instability the reviewer flagged - and
#' falls back to the normal approximation if the profile-likelihood
#' optimizer fails (it can, especially at small n).
gev_shape_ci <- function(fit) {
  na_out <- list(shape = NA_real_, ci_lower = NA_real_, ci_upper = NA_real_, method = NA_character_)
  if (is.null(fit)) return(na_out)
  shape <- tryCatch(unname(fit$results$par["shape"]), error = function(e) NA_real_)
  if (!is.finite(shape)) return(na_out)

  # NB: the generic `ci()` lives in `distillery` (a dependency of extRemes,
  # loaded transitively); `extRemes::ci` does not exist and always errors -
  # this is intentionally the bare, unqualified call, not an oversight.
  try_ci <- function(method) {
    out <- tryCatch(
      suppressWarnings(as.numeric(ci(fit, type = "parameter", which.par = 3, method = method))),
      error = function(e) NULL
    )
    if (!is.null(out) && length(out) >= 3 && all(is.finite(out[c(1, 3)]))) out else NULL
  }
  ci_prof <- try_ci("proflik")
  if (!is.null(ci_prof)) return(list(shape = shape, ci_lower = ci_prof[1], ci_upper = ci_prof[3], method = "proflik"))
  ci_norm <- try_ci("normal")
  if (!is.null(ci_norm)) return(list(shape = shape, ci_lower = ci_norm[1], ci_upper = ci_norm[3], method = "normal"))
  list(shape = shape, ci_lower = NA_real_, ci_upper = NA_real_, method = NA_character_)
}

#' CI on one GEV return level (reviewer Stage 3, Fig. 3d caption promises
#' "95% profile-likelihood confidence intervals" - restoring that here).
#' Tries profile likelihood first, falls back to the normal approximation.
gev_return_level_ci <- function(fit, return_period) {
  try_ci <- function(method) {
    out <- tryCatch(
      suppressWarnings(as.numeric(ci(fit, return.period = return_period, method = method))),
      error = function(e) NULL
    )
    if (!is.null(out) && length(out) >= 3L && all(is.finite(out[c(1, 3)]))) out else NULL
  }
  ci_prof <- try_ci("proflik")
  if (!is.null(ci_prof)) return(list(ci_lower = ci_prof[1], ci_upper = ci_prof[3], method = "proflik"))
  ci_norm <- try_ci("normal")
  if (!is.null(ci_norm)) return(list(ci_lower = ci_norm[1], ci_upper = ci_norm[3], method = "normal"))
  list(ci_lower = NA_real_, ci_upper = NA_real_, method = NA_character_)
}

#' Gringorten plotting positions for annual maxima (reviewer Stage 3, Fig.
#' 3d): the caption calls the scattered points "observed annual maxima", but
#' they had been drawn to sit exactly on the fitted curve at the return-level
#' table's own tick return periods - the plotting-position transform is what
#' actually makes the scatter an independent fit diagnostic rather than a
#' restatement of the curve. `p_i = (i - 0.44) / (n + 0.12)` (Gringorten,
#' 1963); each maximum's empirical, non-exceedance-probability-implied
#' "return period" is `1 / (1 - p_i)`.
gev_plotting_positions <- function(annual_max_values) {
  vals <- annual_max_values[is.finite(annual_max_values)]
  n <- length(vals)
  if (n < 2L) return(tibble::tibble())
  sorted <- sort(vals)
  i <- seq_len(n)
  p <- (i - 0.44) / (n + 0.12)
  tibble::tibble(annual_max_anom = sorted, empirical_return_period = 1 / (1 - p))
}

#' Stationary GEV fit on annual maxima. Attaches the fit object, its shape
#' parameter/CI (reviewer Stage 2, 2.3), and the return-level CIs (reviewer
#' Stage 3, Fig. 3d) as attributes, and flags return periods beyond the
#' number of annual maxima available as extrapolations of the fitted tail
#' rather than interpolations within the observed record.
fit_gev_stationary <- function(annual_max_values, return_periods = c(10, 50, 100, 500, 1000)) {
  vals <- annual_max_values[is.finite(annual_max_values)]
  if (length(vals) < 15L) return(NULL)
  fit <- extRemes::fevd(vals, type = "GEV")
  rl <- extRemes::return.level(fit, return.period = return_periods)
  ci_list <- lapply(return_periods, function(rp) gev_return_level_ci(fit, rp))
  out <- tibble::tibble(
    return_period = return_periods,
    return_level = as.numeric(rl),
    ci_lower = vapply(ci_list, function(x) x$ci_lower, numeric(1)),
    ci_upper = vapply(ci_list, function(x) x$ci_upper, numeric(1)),
    ci_method = vapply(ci_list, function(x) x$method, character(1)),
    extrapolated = return_periods > length(vals)
  )
  shape_info <- gev_shape_ci(fit)
  attr(out, "fit") <- fit
  attr(out, "n_maxima") <- length(vals)
  attr(out, "shape") <- shape_info$shape
  attr(out, "shape_ci_lower") <- shape_info$ci_lower
  attr(out, "shape_ci_upper") <- shape_info$ci_upper
  attr(out, "shape_ci_method") <- shape_info$method
  out
}

#' Pooled-shape GEV (reviewer Stage 2, 2.3): fit all 4 seasons of one series
#' jointly with season-varying location/scale but a SINGLE shared shape
#' parameter, to test whether per-season shape instability (opposite signs,
#' implausible curvature) reflects genuine seasonal difference or is mostly
#' estimation noise from ~75 maxima per per-season fit. `combined_df` needs
#' `annual_max_anom` and a `season` factor/character column.
fit_gev_pooled_shape <- function(combined_df) {
  if (nrow(combined_df) < 40L) return(NULL)
  tryCatch(
    extRemes::fevd(combined_df$annual_max_anom, data = combined_df,
                   location.fun = ~ season, scale.fun = ~ season, type = "GEV"),
    error = function(e) NULL
  )
}

#' Non-stationary GEV: location varies linearly with year.
#' Refits the non-stationary model from jittered starting values and keeps
#' the best (lowest negative log-likelihood) result, so the reported fit is
#' not a poor local optimum. AIC and the LRT statistic are both computed from
#' the same two fitted objects (see the sign note below).
fit_gev_nonstationary <- function(years, annual_max_values, n_restarts = 5L, seed = 20260424) {
  ok <- is.finite(annual_max_values)
  yr <- years[ok]; v <- annual_max_values[ok]
  if (length(v) < 15L) return(list(fit_stat = NULL, fit_ns = NULL, p_lrt = NA_real_,
                                    mu_intercept = NA, mu_slope = NA,
                                    aic_stat = NA_real_, aic_ns = NA_real_,
                                    nllh_stat = NA_real_, nllh_ns = NA_real_,
                                    df_stat = NA_integer_, df_ns = NA_integer_, lrt_stat = NA_real_,
                                    convergence_stat = NA_integer_, convergence_ns = NA_integer_,
                                    n_restarts_improved = NA_integer_))
  yr_centred <- yr - mean(yr)
  fit_s  <- extRemes::fevd(v, type = "GEV")
  fit_ns <- tryCatch(
    extRemes::fevd(v, type = "GEV",
                   location.fun = ~ yr_centred,
                   data = data.frame(yr_centred = yr_centred)),
    error = function(e) NULL
  )
  if (is.null(fit_ns)) {
    return(list(fit_stat = fit_s, fit_ns = NULL, p_lrt = NA_real_,
                mu_intercept = NA, mu_slope = NA,
                aic_stat = NA_real_, aic_ns = NA_real_,
                nllh_stat = NA_real_, nllh_ns = NA_real_,
                df_stat = NA_integer_, df_ns = NA_integer_, lrt_stat = NA_real_,
                convergence_stat = unname(fit_s$results$convergence), convergence_ns = NA_integer_,
                n_restarts_improved = NA_integer_))
  }

  # Refit from jittered starting values; keep the best log-likelihood found.
  best_ns <- fit_ns
  best_ll <- fit_ns$results$value
  n_improved <- 0L
  set.seed(seed)
  init0 <- fit_ns$results$par
  for (i in seq_len(n_restarts)) {
    jitter <- init0 * (1 + stats::runif(length(init0), -0.2, 0.2))
    cand <- tryCatch(
      extRemes::fevd(v, type = "GEV", location.fun = ~ yr_centred,
                     data = data.frame(yr_centred = yr_centred),
                     initial = as.list(jitter)),
      error = function(e) NULL
    )
    if (!is.null(cand) && is.finite(cand$results$value) && cand$results$value < best_ll) {
      best_ll <- cand$results$value
      best_ns <- cand
      n_improved <- n_improved + 1L
    }
  }
  fit_ns <- best_ns

  lrt <- tryCatch(extRemes::lr.test(fit_s, fit_ns),
                  error = function(e) list(p.value = NA_real_))

  # extRemes::fevd stores the NEGATIVE log-likelihood in results$value, so
  # AIC = 2*nllh + 2k. (An earlier version used -2*nllh, flipping the sign of
  # the likelihood term and so reversing which model AIC favoured.) Both AICs
  # and the LRT statistic come from these same two fitted objects.
  nllh_stat <- unname(fit_s$results$value)
  nllh_ns   <- unname(fit_ns$results$value)
  df_stat <- length(fit_s$results$par)
  df_ns   <- length(fit_ns$results$par)
  aic_stat <- 2 * nllh_stat + 2 * df_stat
  aic_ns   <- 2 * nllh_ns   + 2 * df_ns
  lrt_stat <- 2 * (nllh_stat - nllh_ns)

  # Consistency guards: ns nests stat, so (1) D >= 0 up to optimiser
  # tolerance, (2) AIC_ns = AIC_stat + 2*(df_ns - df_stat) - D, and (3) the
  # P-value from lr.test equals the chi-square tail of the D computed here.
  if (is.finite(lrt_stat)) {
    if (lrt_stat < -1e-6) {
      warning("Non-stationary GEV has lower maximised likelihood than the nested stationary fit (D = ",
              signif(lrt_stat, 4), "); optimiser failure suspected.")
    }
    stopifnot(isTRUE(all.equal(aic_ns, aic_stat + 2 * (df_ns - df_stat) - lrt_stat,
                               tolerance = 1e-8)))
    p_check <- stats::pchisq(max(lrt_stat, 0), df = df_ns - df_stat, lower.tail = FALSE)
    if (is.finite(lrt$p.value)) {
      stopifnot(isTRUE(all.equal(as.numeric(lrt$p.value), p_check, tolerance = 1e-4)))
    }
  }

  list(
    fit_stat = fit_s, fit_ns = fit_ns,
    p_lrt = as.numeric(lrt$p.value),
    mu_intercept = unname(fit_ns$results$par["mu0"]),
    mu_slope = unname(fit_ns$results$par["mu1"]),
    aic_stat = aic_stat, aic_ns = aic_ns,
    nllh_stat = nllh_stat, nllh_ns = nllh_ns,
    df_stat = df_stat, df_ns = df_ns, lrt_stat = lrt_stat,
    convergence_stat = unname(fit_s$results$convergence),
    convergence_ns = unname(fit_ns$results$convergence),
    n_restarts_improved = n_improved
  )
}

#' Annual maxima of seasonal anomalies.
seasonal_anomaly_max <- function(df, season, baseline_period) {
  stopifnot(all(c("date", "temp_c") %in% names(df)))
  doy_clim <- df |>
    dplyr::filter(lubridate::year(.data$date) >= baseline_period[1],
                   lubridate::year(.data$date) <= baseline_period[2]) |>
    dplyr::mutate(doy = lubridate::yday(.data$date)) |>
    dplyr::group_by(.data$doy) |>
    dplyr::summarise(clim = mean(.data$temp_c, na.rm = TRUE), .groups = "drop")

  df_an <- df |>
    dplyr::mutate(doy = lubridate::yday(.data$date),
                  month = lubridate::month(.data$date),
                  season_id = dplyr::case_when(
                    .data$month %in% c(12, 1, 2) ~ "DJF",
                    .data$month %in% c(3, 4, 5)  ~ "MAM",
                    .data$month %in% c(6, 7, 8)  ~ "JJA",
                    .data$month %in% c(9, 10, 11) ~ "SON"
                  ),
                  season_year = ifelse(.data$month == 12L,
                                        lubridate::year(.data$date) + 1L,
                                        lubridate::year(.data$date))) |>
    dplyr::left_join(doy_clim, by = "doy") |>
    dplyr::mutate(anom = .data$temp_c - .data$clim) |>
    dplyr::filter(.data$season_id == !!season)

  df_an |>
    dplyr::group_by(.data$season_year) |>
    # Complete seasons only: require all three constituent months to be present.
    # This drops the boundary winters created by the DJF Dec -> year+1 convention
    # (the December-only final "winter" and the first winter missing its December).
    dplyr::filter(dplyr::n_distinct(.data$month) == 3L) |>
    dplyr::summarise(annual_max_anom = max(.data$anom, na.rm = TRUE),
                     .groups = "drop") |>
    dplyr::filter(is.finite(.data$annual_max_anom))
}

#' Classify each season-year as Normal / Elevated / Record-breaking / Record-shattering.
#'
#' The reference is the pre-warming `baseline_period`. Record-breaking = the value
#' exceeds the baseline-period maximum; record-shattering = it exceeds the upper
#' 95% CI of the `rs_return_period`-year return level of a tail-stabilised fit
#' (`tail`, default Gumbel) to the reference distribution. Only post-baseline
#' years are eligible for the breaking/shattering categories — baseline years
#' define the reference and are classified normal/elevated only, which removes
#' the cold-start artifact of a running maximum seeded at the series start.
#' Under `gev_classification = "non_stationary"` the reference return level varies
#' linearly with year. `classify_bound = "upper_ci"` guards the small-sample
#' extrapolation by classifying against the return-level upper CI rather than the
#' (over-confident) point estimate.
classify_record_shattering <- function(maxima_df, gev_classification = "stationary",
                                        rs_return_period = 100,
                                        baseline_period = NULL,
                                        tail = "Gumbel",
                                        classify_bound = "upper_ci") {
  if (nrow(maxima_df) < 15L) return(tibble::tibble())
  maxima_df <- maxima_df |> dplyr::arrange(.data$season_year)

  # Reference sample: baseline-period only for the stationary headline.
  if (gev_classification == "stationary" && !is.null(baseline_period)) {
    in_baseline <- maxima_df$season_year >= baseline_period[1] &
                   maxima_df$season_year <= baseline_period[2]
    fit_vals <- maxima_df$annual_max_anom[in_baseline]
    if (length(fit_vals) < 15L) fit_vals <- maxima_df$annual_max_anom
  } else {
    fit_vals <- maxima_df$annual_max_anom
  }

  fit_s <- extRemes::fevd(fit_vals, type = tail)
  rl_10 <- as.numeric(extRemes::return.level(fit_s, return.period = 10))
  rl_rs_point <- as.numeric(extRemes::return.level(fit_s, return.period = rs_return_period))

  # Guard the small-sample extrapolation: classify against the upper 95% CI of
  # the return level rather than the over-confident point estimate. Tries
  # profile likelihood first (reviewer Stage 2, 2.3 - more reliable than the
  # normal approximation for a small-sample, possibly boundary-adjacent
  # shape), falling back to the normal approximation if it fails to converge.
  # NB: `ci()` (unqualified) is the correct call - the generic lives in
  # `distillery`, and `extRemes::ci` does not exist and always errors, which
  # had silently defeated this entire upper_ci guard (always falling back to
  # the point estimate `rl_rs_point` below) prior to this fix.
  rl_rs_bound <- rl_rs_point
  ci_method_used <- NA_character_
  if (identical(classify_bound, "upper_ci")) {
    get_upper <- function(method) {
      out <- tryCatch(
        suppressWarnings(as.numeric(ci(fit_s, return.period = rs_return_period, method = method))),
        error = function(e) NULL)
      if (!is.null(out) && length(out) >= 3L && is.finite(out[3])) out[3] else NULL
    }
    up <- get_upper("proflik")
    if (!is.null(up)) {
      rl_rs_bound <- up; ci_method_used <- "proflik"
    } else {
      up <- get_upper("normal")
      if (!is.null(up)) { rl_rs_bound <- up; ci_method_used <- "normal" }
    }
  }

  # Year-specific threshold under the non-stationary reference.
  if (gev_classification == "non_stationary") {
    yr_c <- maxima_df$season_year - mean(maxima_df$season_year)
    fit_ns <- tryCatch(
      extRemes::fevd(maxima_df$annual_max_anom, type = tail,
                      location.fun = ~ yr_c,
                      data = data.frame(yr_c = yr_c)),
      error = function(e) NULL
    )
    if (!is.null(fit_ns)) {
      rl_seq <- as.numeric(extRemes::return.level(fit_ns, return.period = rs_return_period))
      rl_rs_thresh <- if (length(rl_seq) == nrow(maxima_df)) rl_seq else rep(rl_rs_bound, nrow(maxima_df))
    } else {
      rl_rs_thresh <- rep(rl_rs_bound, nrow(maxima_df))
    }
  } else {
    rl_rs_thresh <- rep(rl_rs_bound, nrow(maxima_df))
  }

  # Pre-warming reference maximum and post-baseline eligibility.
  if (!is.null(baseline_period)) {
    bl_vals <- maxima_df$annual_max_anom[maxima_df$season_year >= baseline_period[1] &
                                         maxima_df$season_year <= baseline_period[2]]
    baseline_max <- if (length(bl_vals)) max(bl_vals, na.rm = TRUE) else max(maxima_df$annual_max_anom, na.rm = TRUE)
    post_baseline <- maxima_df$season_year > baseline_period[2]
  } else {
    baseline_max <- max(maxima_df$annual_max_anom, na.rm = TRUE)
    post_baseline <- rep(TRUE, nrow(maxima_df))
  }

  is_breaking   <- post_baseline & (maxima_df$annual_max_anom > baseline_max)
  is_shattering <- post_baseline & (maxima_df$annual_max_anom > rl_rs_thresh)

  classification <- dplyr::case_when(
    is_shattering ~ "record_shattering",
    is_breaking   ~ "record_breaking",
    maxima_df$annual_max_anom < rl_10 ~ "normal",
    TRUE          ~ "elevated"
  )

  tibble::tibble(
    season_year = maxima_df$season_year,
    annual_max_anom = maxima_df$annual_max_anom,
    rl_10 = rl_10,
    rl_rs = rl_rs_thresh,
    rl_rs_point_estimate = rl_rs_point,
    rl_rs_ci_method = ci_method_used,
    is_breaking = is_breaking,
    is_shattering = is_shattering,
    classification = classification
  )
}

#' Run EVA + classification for every (series × season).
#'
#' Computes the record-shattering classification under BOTH the stationary
#' and non-stationary GEV. The `rs_classification` argument selects the
#' headline classification reported in the manuscript; the alternative is
#' written as a sensitivity table.
run_eva_all <- function(series_data, baseline_period,
                        return_periods = c(10, 50, 100, 500, 1000),
                        rs_classification = "stationary",
                        rs_return_period = 100,
                        rs_tail = "Gumbel",
                        rs_classify_bound = "upper_ci") {
  alt_classification <- if (rs_classification == "stationary") "non_stationary" else "stationary"

  combos <- expand.grid(series_id = names(series_data),
                        season = c("DJF", "MAM", "JJA", "SON"),
                        stringsAsFactors = FALSE)
  out_rl <- list()
  out_class <- list()
  out_class_alt <- list()
  out_ns <- list()
  out_shape <- list()
  out_positions <- list()
  maxima_by_series <- list()  # accumulated for the pooled-shape fit, below
  for (i in seq_len(nrow(combos))) {
    sid <- combos$series_id[i]; ssn <- combos$season[i]
    maxima <- seasonal_anomaly_max(series_data[[sid]], ssn, baseline_period)
    if (nrow(maxima) < 15L) next

    maxima_by_series[[sid]] <- dplyr::bind_rows(
      maxima_by_series[[sid]],
      dplyr::mutate(maxima, season = ssn)
    )

    rl <- fit_gev_stationary(maxima$annual_max_anom, return_periods)
    if (!is.null(rl)) {
      rl$series_id <- sid; rl$season <- ssn
      out_rl[[length(out_rl) + 1L]] <- rl
      out_shape[[length(out_shape) + 1L]] <- tibble::tibble(
        series_id = sid, season = ssn,
        shape = attr(rl, "shape"), shape_ci_lower = attr(rl, "shape_ci_lower"),
        shape_ci_upper = attr(rl, "shape_ci_upper"), shape_ci_method = attr(rl, "shape_ci_method"),
        n_maxima = attr(rl, "n_maxima")
      )
    }

    pos <- gev_plotting_positions(maxima$annual_max_anom)
    if (nrow(pos) > 0L) {
      pos$series_id <- sid; pos$season <- ssn
      out_positions[[length(out_positions) + 1L]] <- pos
    }

    ns <- fit_gev_nonstationary(maxima$season_year, maxima$annual_max_anom)
    out_ns[[length(out_ns) + 1L]] <- tibble::tibble(
      series_id = sid, season = ssn,
      mu_intercept = ns$mu_intercept, mu_slope = ns$mu_slope,
      aic_stationary = ns$aic_stat, aic_ns = ns$aic_ns,
      nllh_stationary = ns$nllh_stat, nllh_ns = ns$nllh_ns,
      df_stationary = ns$df_stat, df_ns = ns$df_ns,
      lrt_stat = ns$lrt_stat, p_lrt = ns$p_lrt,
      p_lrt_text = ifelse(is.na(ns$p_lrt), NA_character_,
                          ifelse(ns$p_lrt < 0.001, "<0.001", sprintf("%.3f", ns$p_lrt))),
      delta_aic = ns$aic_ns - ns$aic_stat,
      convergence_stationary = ns$convergence_stat, convergence_ns = ns$convergence_ns,
      n_restarts_improved = ns$n_restarts_improved
    )

    cl <- classify_record_shattering(maxima,
                                     gev_classification = rs_classification,
                                     rs_return_period = rs_return_period,
                                     baseline_period = baseline_period,
                                     tail = rs_tail,
                                     classify_bound = rs_classify_bound)
    if (nrow(cl) > 0L) {
      cl$series_id <- sid; cl$season <- ssn
      cl$gev_mode <- rs_classification
      out_class[[length(out_class) + 1L]] <- cl
    }

    cl_alt <- classify_record_shattering(maxima,
                                          gev_classification = alt_classification,
                                          rs_return_period = rs_return_period,
                                          baseline_period = baseline_period,
                                          tail = rs_tail,
                                          classify_bound = rs_classify_bound)
    if (nrow(cl_alt) > 0L) {
      cl_alt$series_id <- sid; cl_alt$season <- ssn
      cl_alt$gev_mode <- alt_classification
      out_class_alt[[length(out_class_alt) + 1L]] <- cl_alt
    }
  }
  return_levels <- dplyr::bind_rows(out_rl)
  shape_summary <- dplyr::bind_rows(out_shape)

  # Pooled-shape sensitivity (reviewer Stage 2, 2.3): one shape parameter per
  # series shared across all 4 seasons, vs. the per-season shapes above -
  # tests whether the per-season shape instability (opposite signs across
  # seasons of the same basin) is genuine or mostly small-sample noise.
  out_pooled <- list()
  for (sid in names(maxima_by_series)) {
    combined <- maxima_by_series[[sid]]
    pooled_fit <- fit_gev_pooled_shape(combined)
    if (is.null(pooled_fit)) next
    pooled_shape_info <- gev_shape_ci(pooled_fit)
    rl_pooled <- tryCatch(as.numeric(extRemes::return.level(pooled_fit, return.period = rs_return_period)),
                          error = function(e) NULL)
    combined$pooled_return_level <- if (!is.null(rl_pooled) && length(rl_pooled) == nrow(combined)) rl_pooled else NA_real_

    per_season_rl <- return_levels |>
      dplyr::filter(.data$series_id == sid, .data$return_period == rs_return_period) |>
      dplyr::select("season", per_season_return_level = "return_level")
    per_season_sh <- shape_summary |>
      dplyr::filter(.data$series_id == sid) |>
      dplyr::select("season", per_season_shape = "shape")

    out_pooled[[length(out_pooled) + 1L]] <- combined |>
      dplyr::distinct(.data$season, .data$pooled_return_level) |>
      dplyr::mutate(series_id = sid, pooled_shape = pooled_shape_info$shape) |>
      dplyr::left_join(per_season_rl, by = "season") |>
      dplyr::left_join(per_season_sh, by = "season")
  }

  list(
    return_levels = return_levels,
    nonstationary = dplyr::bind_rows(out_ns),
    classification = dplyr::bind_rows(out_class),
    classification_alt = dplyr::bind_rows(out_class_alt),
    shape_summary = shape_summary,
    pooled_shape = dplyr::bind_rows(out_pooled),
    plotting_positions = dplyr::bind_rows(out_positions)
  )
}

write_eva_outputs <- function(eva_result, paths) {
  for (p in paths) dir.create(dirname(p), recursive = TRUE, showWarnings = FALSE)
  readr::write_csv(eva_result$return_levels, paths$return_levels)
  readr::write_csv(eva_result$nonstationary, paths$nonstationary)
  readr::write_csv(eva_result$classification, paths$classification)
  if (!is.null(paths$classification_alt) && !is.null(eva_result$classification_alt)) {
    readr::write_csv(eva_result$classification_alt, paths$classification_alt)
  }
  # Filtered table of just the non-stationary record-shattering events (for the
  # Extended Data table, which otherwise shows only early "normal" rows).
  if (!is.null(paths$classification_alt_events) && !is.null(eva_result$classification_alt)) {
    ev <- eva_result$classification_alt |>
      dplyr::filter(.data$is_shattering) |>
      dplyr::arrange(.data$series_id, .data$season, .data$season_year)
    readr::write_csv(ev, paths$classification_alt_events)
  }
  if (!is.null(paths$shape_summary) && !is.null(eva_result$shape_summary)) {
    readr::write_csv(eva_result$shape_summary, paths$shape_summary)
  }
  if (!is.null(paths$pooled_shape) && !is.null(eva_result$pooled_shape)) {
    readr::write_csv(eva_result$pooled_shape, paths$pooled_shape)
  }
  if (!is.null(paths$plotting_positions) && !is.null(eva_result$plotting_positions)) {
    readr::write_csv(eva_result$plotting_positions, paths$plotting_positions)
  }
  paths
}
