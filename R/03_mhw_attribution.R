library(tidyverse)
library(lubridate)

`%||%` <- function(a, b) if (is.null(a) || length(a) == 0) b else a

#' Compare MHW characteristics pre vs post-ToE for one series.
mhw_pre_post_toe <- function(events, toe_year_per_series) {
  if (nrow(events) == 0L) return(tibble::tibble())
  events <- events |>
    dplyr::mutate(year = lubridate::year(.data$date_start),
                  period = ifelse(.data$year < toe_year_per_series, "pre", "post"))

  events |>
    dplyr::group_by(.data$period) |>
    dplyr::summarise(
      n_events = dplyr::n(),
      mean_duration_days = mean(.data$duration, na.rm = TRUE),
      max_duration_days = max(.data$duration, na.rm = TRUE),
      mean_intensity_max = mean(.data$intensity_max, na.rm = TRUE),
      mean_intensity_mean = mean(.data$intensity_mean, na.rm = TRUE),
      mean_intensity_cumulative = mean(.data$intensity_cumulative, na.rm = TRUE),
      .groups = "drop"
    )
}

#' Compute MHW-based FAR using pre/post-ToE periods.
compute_mhw_far <- function(pre_post_summary, n_years_pre, n_years_post) {
  pre  <- pre_post_summary |> dplyr::filter(.data$period == "pre")
  post <- pre_post_summary |> dplyr::filter(.data$period == "post")
  if (nrow(pre) == 0 || nrow(post) == 0) {
    return(list(rr = NA_real_, far = NA_real_,
                n_events_pre = NA, n_events_post = NA,
                rate_pre = NA, rate_post = NA))
  }
  rate_pre  <- pre$n_events / n_years_pre
  rate_post <- post$n_events / n_years_post
  rr <- rate_post / rate_pre
  list(
    rr = rr,
    far = if (!is.na(rr) && rr > 0) 1 - 1 / rr else NA_real_,
    n_events_pre = pre$n_events,
    n_events_post = post$n_events,
    rate_pre = rate_pre,
    rate_post = rate_post
  )
}

#' Run MHW attribution for all series given events tables and ToE per series.
run_mhw_attribution_all <- function(events_per_series, toe_table) {
  toe_by_series <- toe_table |>
    dplyr::filter(!is.na(.data$toe_year)) |>
    dplyr::group_by(.data$series_id) |>
    dplyr::summarise(toe_year = stats::median(.data$toe_year, na.rm = TRUE),
                     .groups = "drop")

  purrr::imap_dfr(events_per_series, function(events, sid) {
    toe_y <- toe_by_series$toe_year[toe_by_series$series_id == sid]
    if (length(toe_y) == 0 || is.na(toe_y)) return(tibble::tibble(series_id = sid))
    summ <- mhw_pre_post_toe(events, toe_y)
    far <- compute_mhw_far(summ, n_years_pre = toe_y - 1950 + 1,
                                n_years_post = 2024 - toe_y + 1)
    pre_dur  <- summ$mean_duration_days[summ$period == "pre"]
    post_dur <- summ$mean_duration_days[summ$period == "post"]
    pre_int  <- summ$mean_intensity_mean[summ$period == "pre"]
    post_int <- summ$mean_intensity_mean[summ$period == "post"]
    pre_cum  <- summ$mean_intensity_cumulative[summ$period == "pre"]
    post_cum <- summ$mean_intensity_cumulative[summ$period == "post"]

    tibble::tibble(
      series_id = sid,
      toe_year = toe_y,
      n_events_pre = far$n_events_pre %||% NA_integer_,
      n_events_post = far$n_events_post %||% NA_integer_,
      rate_pre_per_year = far$rate_pre %||% NA_real_,
      rate_post_per_year = far$rate_post %||% NA_real_,
      risk_ratio = far$rr %||% NA_real_,
      far = far$far %||% NA_real_,
      mean_duration_pre = pre_dur %||% NA_real_,
      mean_duration_post = post_dur %||% NA_real_,
      duration_change_pct = if (length(pre_dur) > 0 && length(post_dur) > 0)
        100 * (post_dur / pre_dur - 1) else NA_real_,
      mean_intensity_pre = pre_int %||% NA_real_,
      mean_intensity_post = post_int %||% NA_real_,
      mean_cumulative_intensity_pre = pre_cum %||% NA_real_,
      mean_cumulative_intensity_post = post_cum %||% NA_real_
    )
  })
}
