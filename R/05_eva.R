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
    dplyr::summarise(annual_max_anom = max(.data$anom, na.rm = TRUE),
                     .groups = "drop") |>
    dplyr::filter(is.finite(.data$annual_max_anom))
}

#' Classify each season-year as Normal / Record-breaking / Record-shattering.
#'
#' Under `gev_classification = "stationary"` the GEV is fitted on the
#' `baseline_period` only (pre-warming reference, following Fischer et al. 2021),
#' and ALL years are compared to those fixed thresholds. Under `"non_stationary"`
#' the GEV is fitted on the full series with a linearly time-varying location
#' parameter, and each year is compared to the year-specific 1000-yr return level.
classify_record_shattering <- function(maxima_df, gev_classification = "stationary",
                                        rs_return_period = 1000,
                                        baseline_period = NULL) {
  if (nrow(maxima_df) < 15L) return(tibble::tibble())
  maxima_df <- maxima_df |> dplyr::arrange(.data$season_year)

  if (gev_classification == "stationary" && !is.null(baseline_period)) {
    in_baseline <- maxima_df$season_year >= baseline_period[1] &
                   maxima_df$season_year <= baseline_period[2]
    fit_vals <- maxima_df$annual_max_anom[in_baseline]
    if (length(fit_vals) < 15L) fit_vals <- maxima_df$annual_max_anom
  } else {
    fit_vals <- maxima_df$annual_max_anom
  }
  fit_s <- extRemes::fevd(fit_vals, type = "GEV")
  rl_10   <- as.numeric(extRemes::return.level(fit_s, return.period = 10))
  rl_1000 <- as.numeric(extRemes::return.level(fit_s, return.period = rs_return_period))

  if (gev_classification == "non_stationary") {
    yr_c <- maxima_df$season_year - mean(maxima_df$season_year)
    fit_ns <- tryCatch(
      extRemes::fevd(maxima_df$annual_max_anom, type = "GEV",
                      location.fun = ~ yr_c,
                      data = data.frame(yr_c = yr_c)),
      error = function(e) NULL
    )
    if (!is.null(fit_ns)) {
      rl_seq <- as.numeric(extRemes::return.level(fit_ns, return.period = rs_return_period))
      if (length(rl_seq) == nrow(maxima_df)) {
        rl_1000_ns <- rl_seq
      } else {
        rl_1000_ns <- rep(rl_1000, nrow(maxima_df))
      }
    } else {
      rl_1000_ns <- rep(rl_1000, nrow(maxima_df))
    }
  } else {
    rl_1000_ns <- rep(rl_1000, nrow(maxima_df))
  }

  running_max <- cummax(maxima_df$annual_max_anom)
  prev_max <- c(-Inf, running_max[-length(running_max)])
  is_breaking <- maxima_df$annual_max_anom > prev_max
  is_shattering <- maxima_df$annual_max_anom > rl_1000_ns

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
    rl_1000_ns = rl_1000_ns,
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
                        rs_classification = "stationary") {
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
                                     baseline_period = baseline_period)
    if (nrow(cl) > 0L) {
      cl$series_id <- sid; cl$season <- ssn
      cl$gev_mode <- rs_classification
      out_class[[length(out_class) + 1L]] <- cl
    }

    cl_alt <- classify_record_shattering(maxima,
                                          gev_classification = alt_classification,
                                          baseline_period = baseline_period)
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
  paths
}
