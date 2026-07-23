library(tidyverse)
library(lubridate)
library(extRemes)

#' Stationary GEV fit on annual maxima.
fit_gev_stationary <- function(annual_max_values, return_periods = c(10, 50, 100, 500, 1000)) {
  vals <- annual_max_values[is.finite(annual_max_values)]
  if (length(vals) < 15L) return(NULL)
  fit <- extRemes::fevd(vals, type = "GEV")
  rl <- extRemes::return.level(fit, return.period = return_periods)
  tibble::tibble(
    return_period = return_periods,
    return_level = as.numeric(rl)
  )
}

#' Non-stationary GEV: location varies linearly with year.
fit_gev_nonstationary <- function(years, annual_max_values) {
  ok <- is.finite(annual_max_values)
  yr <- years[ok]; v <- annual_max_values[ok]
  if (length(v) < 15L) return(list(fit_stat = NULL, fit_ns = NULL, p_lrt = NA_real_,
                                    mu_intercept = NA, mu_slope = NA,
                                    aic_stat = NA, aic_ns = NA))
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
                aic_stat = NA, aic_ns = NA))
  }
  lrt <- tryCatch(extRemes::lr.test(fit_s, fit_ns),
                  error = function(e) list(p.value = NA_real_))
  list(
    fit_stat = fit_s, fit_ns = fit_ns,
    p_lrt = as.numeric(lrt$p.value),
    mu_intercept = unname(fit_ns$results$par["mu0"]),
    mu_slope = unname(fit_ns$results$par["mu1"]),
    aic_stat = -2 * fit_s$results$value + 2 * length(fit_s$results$par),
    aic_ns   = -2 * fit_ns$results$value + 2 * length(fit_ns$results$par)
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
  # the return level rather than the over-confident point estimate.
  rl_rs_bound <- rl_rs_point
  if (identical(classify_bound, "upper_ci")) {
    ci_rs <- tryCatch(
      extRemes::ci(fit_s, return.period = rs_return_period, method = "normal"),
      error = function(e) NULL)
    up <- suppressWarnings(as.numeric(ci_rs))
    if (length(up) >= 3L && is.finite(up[3])) rl_rs_bound <- up[3]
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
  for (i in seq_len(nrow(combos))) {
    sid <- combos$series_id[i]; ssn <- combos$season[i]
    maxima <- seasonal_anomaly_max(series_data[[sid]], ssn, baseline_period)
    if (nrow(maxima) < 15L) next

    rl <- fit_gev_stationary(maxima$annual_max_anom, return_periods)
    if (!is.null(rl)) {
      rl$series_id <- sid; rl$season <- ssn
      out_rl[[length(out_rl) + 1L]] <- rl
    }

    ns <- fit_gev_nonstationary(maxima$season_year, maxima$annual_max_anom)
    out_ns[[length(out_ns) + 1L]] <- tibble::tibble(
      series_id = sid, season = ssn,
      mu_intercept = ns$mu_intercept, mu_slope = ns$mu_slope,
      aic_stationary = ns$aic_stat, aic_ns = ns$aic_ns,
      p_lrt = ns$p_lrt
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
  list(
    return_levels = dplyr::bind_rows(out_rl),
    nonstationary = dplyr::bind_rows(out_ns),
    classification = dplyr::bind_rows(out_class),
    classification_alt = dplyr::bind_rows(out_class_alt)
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
  paths
}
