library(tidyverse)
library(KFAS)

`%||%` <- function(a, b) if (is.null(a)) b else a

#' Compute seasonal mean of a monthly driver index.
#' DJF includes Dec → next year (consistent with seasonal_means.R).
seasonal_driver_means <- function(driver_df) {
  stopifnot(all(c("year", "month", "value") %in% names(driver_df)))
  driver_df |>
    dplyr::mutate(
      season = dplyr::case_when(
        .data$month %in% c(12, 1, 2) ~ "DJF",
        .data$month %in% c(3, 4, 5)  ~ "MAM",
        .data$month %in% c(6, 7, 8)  ~ "JJA",
        .data$month %in% c(9, 10, 11) ~ "SON"
      ),
      season_year = ifelse(.data$month == 12L, .data$year + 1L, .data$year)
    ) |>
    dplyr::group_by(.data$season_year, .data$season) |>
    dplyr::summarise(value = mean(.data$value, na.rm = TRUE),
                     n_months = dplyr::n(), .groups = "drop") |>
    dplyr::filter(.data$n_months >= 2L) |>
    dplyr::transmute(season_year = as.integer(.data$season_year),
                     season = .data$season,
                     value = .data$value) |>
    dplyr::arrange(.data$season_year, .data$season)
}

#' Apply integer lag (years) to a seasonal driver: shifts driver values forward
#' so that lag-`k` driver in year `t` is driver in year `t-k`.
apply_lag <- function(driver_seasonal, k) {
  if (k == 0L) return(driver_seasonal)
  driver_seasonal |>
    dplyr::mutate(season_year = .data$season_year + as.integer(k))
}

#' Fit DLM and find optimal lag (minimum residual variance after fit).
#' Returns list with best_lag, gamma, ci, and rmse.
fit_dlm_with_lag_search <- function(y_df, x_df_seasonal, lag_grid) {
  best <- list(rmse = Inf)
  for (k in lag_grid) {
    x_shifted <- apply_lag(x_df_seasonal, k)
    j <- dplyr::inner_join(y_df, x_shifted, by = "season_year")
    if (nrow(j) < 15) next
    res <- tryCatch(
      dlm_one_driver(j$mean_temp_c, j$value),
      error = function(e) list(gamma = NA_real_, ci_lower = NA, ci_upper = NA, se = NA)
    )
    if (is.na(res$gamma)) next
    fitted <- mean(j$mean_temp_c, na.rm = TRUE) + res$gamma * (j$value - mean(j$value, na.rm = TRUE))
    rmse <- sqrt(mean((j$mean_temp_c - fitted)^2, na.rm = TRUE))
    if (rmse < best$rmse) {
      best <- list(
        best_lag = k,
        gamma = res$gamma,
        ci_lower = res$ci_lower,
        ci_upper = res$ci_upper,
        rmse = rmse,
        n = nrow(j),
        q_level = res$q_level %||% NA_real_,
        h_obs = res$h_obs %||% NA_real_,
        q_over_h = res$q_over_h %||% NA_real_
      )
    }
  }
  if (is.infinite(best$rmse)) return(list(best_lag = NA_integer_, gamma = NA_real_,
                                           ci_lower = NA, ci_upper = NA,
                                           rmse = NA, n = 0L,
                                           q_level = NA_real_, h_obs = NA_real_, q_over_h = NA_real_))
  best
}

#' Run seasonal DLM for every (series × season × driver) with lag search.
run_dlm_seasonal_all <- function(seasonal_temp_table, seasonal_drivers, lag_grids) {
  combos <- expand.grid(
    series_id = unique(seasonal_temp_table$series_id),
    season = c("DJF", "MAM", "JJA", "SON"),
    driver = names(seasonal_drivers),
    stringsAsFactors = FALSE
  )
  purrr::pmap_dfr(combos, function(series_id, season, driver) {
    y_df <- seasonal_temp_table |>
      dplyr::filter(.data$series_id == !!series_id, .data$season == !!season) |>
      dplyr::transmute(.data$season_year, .data$mean_temp_c)
    x_df <- seasonal_drivers[[driver]] |>
      dplyr::filter(.data$season == !!season) |>
      dplyr::transmute(.data$season_year, .data$value)
    res <- fit_dlm_with_lag_search(y_df, x_df, lag_grids[[driver]])
    tibble::tibble(
      series_id = series_id, season = season, driver = driver,
      best_lag = res$best_lag,
      gamma = res$gamma, ci_lower = res$ci_lower, ci_upper = res$ci_upper,
      rmse = res$rmse, n_obs = res$n,
      detected = !is.na(res$ci_lower) & res$ci_lower > 0,
      q_level = res$q_level, h_obs = res$h_obs, q_over_h = res$q_over_h
    )
  })
}

#' Run the seasonal DLM at a FIXED lag per driver rather than searching a
#' grid (reviewer Stage 2, Task 2.8): data-adaptive lag selection with no
#' correction inflates gamma and detection rates, since the lag minimising
#' in-sample RMSE is chosen from up to 3 (NAO) x 6 (AMO) candidates per
#' (series x season). `fixed_lags` is a named list, e.g.
#' `list(NAO = 1, AMO = 3)` (physically motivated: NAO's atmospheric
#' influence on sea temperature is closer to immediate, AMO's basin-scale
#' thermal inertia acts over a few years).
run_dlm_seasonal_fixed_lag <- function(seasonal_temp_table, seasonal_drivers, fixed_lags) {
  combos <- expand.grid(
    series_id = unique(seasonal_temp_table$series_id),
    season = c("DJF", "MAM", "JJA", "SON"),
    driver = names(fixed_lags),
    stringsAsFactors = FALSE
  )
  purrr::pmap_dfr(combos, function(series_id, season, driver) {
    y_df <- seasonal_temp_table |>
      dplyr::filter(.data$series_id == !!series_id, .data$season == !!season) |>
      dplyr::transmute(.data$season_year, .data$mean_temp_c)
    x_df <- seasonal_drivers[[driver]] |>
      dplyr::filter(.data$season == !!season) |>
      dplyr::transmute(.data$season_year, .data$value)
    x_shifted <- apply_lag(x_df, fixed_lags[[driver]])
    j <- dplyr::inner_join(y_df, x_shifted, by = "season_year")
    res <- if (nrow(j) < 15) {
      list(gamma = NA_real_, ci_lower = NA_real_, ci_upper = NA_real_)
    } else {
      tryCatch(dlm_one_driver(j$mean_temp_c, j$value),
               error = function(e) list(gamma = NA_real_, ci_lower = NA_real_, ci_upper = NA_real_))
    }
    tibble::tibble(
      series_id = series_id, season = season, driver = driver,
      fixed_lag = fixed_lags[[driver]],
      gamma = res$gamma, ci_lower = res$ci_lower, ci_upper = res$ci_upper,
      n_obs = nrow(j),
      detected = !is.na(res$ci_lower) & res$ci_lower > 0
    )
  })
}

#' Aggregate seasonal DLM results to per-(series × driver) headline:
#' median γ across the 4 seasons; detected if any season detected.
summarise_seasonal_to_series <- function(dlm_seasonal) {
  dlm_seasonal |>
    dplyr::group_by(.data$series_id, .data$driver) |>
    dplyr::summarise(
      gamma_median_seasons = stats::median(.data$gamma, na.rm = TRUE),
      gamma_min_seasons = min(.data$gamma, na.rm = TRUE),
      gamma_max_seasons = max(.data$gamma, na.rm = TRUE),
      n_detected_seasons = sum(.data$detected, na.rm = TRUE),
      detected_any = any(.data$detected, na.rm = TRUE),
      .groups = "drop"
    )
}
