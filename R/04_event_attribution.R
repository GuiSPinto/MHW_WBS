library(tidyverse)
library(mgcv)

`%||%` <- function(a, b) if (is.null(a) || (length(a) == 1 && is.na(a))) b else a

#' Compute annual cumulative MHW intensity (E2, °C-days) per series-year.
annual_e2 <- function(events) {
  if (nrow(events) == 0L) return(tibble::tibble())
  events |>
    dplyr::mutate(year = lubridate::year(.data$date_start)) |>
    dplyr::group_by(.data$year) |>
    dplyr::summarise(e2_cdays = sum(.data$intensity_cumulative, na.rm = TRUE),
                     n_events = dplyr::n(),
                     .groups = "drop")
}

#' Fit GAM with smooth s(year, k) and REML; return de-forced annual values.
#' Also returns the smooth-term-only effective degrees of freedom (`edf`
#' attribute on the result, i.e. excluding the model intercept, matching how
#' EDF is conventionally reported for a GAM smooth) so endpoint flexibility
#' can be reported (reviewer Stage 2, 2.5): a REML smooth with k=8 can spend
#' nearly all its freedom (max k-1 = 7) tracking the final few observations,
#' which compresses the counterfactual right where the factual-period PR is
#' evaluated.
gam_deforce <- function(annual_df, k = 8, early_period = c(1982, 2000)) {
  if (nrow(annual_df) < 15L) return(NULL)
  annual_df <- annual_df |> dplyr::arrange(.data$year)
  fit <- mgcv::gam(e2_cdays ~ s(year, k = k), data = annual_df, method = "REML")
  fitted <- stats::predict(fit, newdata = annual_df)
  resid <- annual_df$e2_cdays - fitted
  early_mean <- mean(annual_df$e2_cdays[annual_df$year >= early_period[1] &
                                          annual_df$year <= early_period[2]],
                     na.rm = TRUE)
  out <- annual_df |>
    dplyr::mutate(
      fitted_trend = as.numeric(fitted),
      # Counterfactual E2 is a cumulative intensity and cannot be negative;
      # floor the additive reconstruction at zero. Thresholds are all > 0, so
      # exceedance counts (and hence PR/FAR) are unaffected — this only removes
      # the unphysical sub-zero excursions from the reconstructed series.
      e2_deforced = pmax(0, as.numeric(early_mean + resid))
    )
  attr(out, "edf") <- unname(summary(fit)$s.table[, "edf"])
  out
}

#' De-force with an explicit trend specification, for the endpoint-flexibility
#' sensitivity (reviewer Stage 2, 2.5): `method` is "gam" (smooth, tunable k),
#' "linear" (single global trend, no endpoint flexibility at all) or "monotone"
#' (isotonic regression via `stats::isoreg` — base R, enforces a non-decreasing
#' trend without a smoothing parameter to tune, unlike a penalised spline).
gam_deforce_variant <- function(annual_df, method = "gam", k = 8,
                                early_period = c(1982, 2000)) {
  if (nrow(annual_df) < 15L) return(NULL)
  annual_df <- annual_df |> dplyr::arrange(.data$year)
  if (method == "gam") {
    fit <- mgcv::gam(e2_cdays ~ s(year, k = k), data = annual_df, method = "REML")
    fitted <- as.numeric(stats::predict(fit, newdata = annual_df))
    edf <- unname(summary(fit)$s.table[, "edf"])  # smooth-only, excludes intercept
  } else if (method == "linear") {
    fit <- stats::lm(e2_cdays ~ year, data = annual_df)
    fitted <- as.numeric(stats::predict(fit, newdata = annual_df))
    edf <- 1  # slope only, excludes intercept (matches the smooth-only convention above)
  } else if (method == "monotone") {
    iso <- stats::isoreg(annual_df$year, annual_df$e2_cdays)
    fitted <- iso$yf
    edf <- length(unique(fitted))  # number of distinct monotone steps
  } else {
    stop("Unknown method: ", method)
  }
  resid <- annual_df$e2_cdays - fitted
  early_mean <- mean(annual_df$e2_cdays[annual_df$year >= early_period[1] &
                                          annual_df$year <= early_period[2]],
                     na.rm = TRUE)
  out <- annual_df |>
    dplyr::mutate(fitted_trend = fitted,
                  e2_deforced = pmax(0, early_mean + resid))
  attr(out, "edf") <- edf
  out
}

#' Continuity-corrected (Haldane-Anscombe) probability estimate.
haldane_anscombe <- function(x, n) (x + 0.5) / (n + 1)

#' Compute PR + FAR for E2 exceedance at a single threshold.
pr_far_e2_one <- function(deforced_df, threshold, factual_period) {
  fact <- deforced_df |> dplyr::filter(.data$year >= factual_period[1],
                                         .data$year <= factual_period[2])
  n_fact <- nrow(fact)
  x_fact <- sum(fact$e2_cdays > threshold, na.rm = TRUE)
  x_cf   <- sum(fact$e2_deforced > threshold, na.rm = TRUE)
  p1 <- haldane_anscombe(x_fact, n_fact)
  p0 <- haldane_anscombe(x_cf, n_fact)
  pr <- p1 / p0
  far <- 1 - p0 / p1
  list(threshold = threshold, n = n_fact,
       x_factual = x_fact, x_counterfactual = x_cf,
       p1 = p1, p0 = p0, pr = pr, far = far)
}

#' Bootstrap PR/FAR by resampling annual E2 values.
bootstrap_pr_far <- function(deforced_df, threshold, factual_period,
                             n_boot = 5000, seed = 20260424) {
  set.seed(seed)
  fact <- deforced_df |> dplyr::filter(.data$year >= factual_period[1],
                                         .data$year <= factual_period[2])
  n <- nrow(fact)
  pr_boot <- numeric(n_boot)
  far_boot <- numeric(n_boot)
  for (b in seq_len(n_boot)) {
    idx <- sample.int(n, n, replace = TRUE)
    boot <- fact[idx, ]
    x_fact <- sum(boot$e2_cdays > threshold, na.rm = TRUE)
    x_cf   <- sum(boot$e2_deforced > threshold, na.rm = TRUE)
    p1 <- haldane_anscombe(x_fact, n)
    p0 <- haldane_anscombe(x_cf, n)
    pr_boot[b]  <- p1 / p0
    far_boot[b] <- 1 - p0 / p1
  }
  list(
    pr_ci = stats::quantile(pr_boot, c(0.025, 0.975), na.rm = TRUE),
    far_ci = stats::quantile(far_boot, c(0.025, 0.975), na.rm = TRUE)
  )
}

#' PR + FAR across a threshold grid for one series.
threshold_sensitivity <- function(deforced_df, threshold_grid, factual_period,
                                  n_boot = 5000) {
  purrr::map_dfr(threshold_grid, function(thr) {
    pf <- pr_far_e2_one(deforced_df, thr, factual_period)
    boot <- bootstrap_pr_far(deforced_df, thr, factual_period, n_boot)
    tibble::tibble(
      threshold = thr,
      n = pf$n,
      x_factual = pf$x_factual,
      x_counterfactual = pf$x_counterfactual,
      pr = pf$pr, pr_ci_lower = unname(boot$pr_ci[1]),
      pr_ci_upper = unname(boot$pr_ci[2]),
      far = pf$far, far_ci_lower = unname(boot$far_ci[1]),
      far_ci_upper = unname(boot$far_ci[2])
    )
  })
}

#' Run event attribution for all series.
run_event_attribution_all <- function(events_per_series, gam_k, gam_method,
                                       e2_threshold_main, e2_threshold_grid,
                                       n_boot, factual_period, early_period) {
  thr_grid <- seq(e2_threshold_grid[1], e2_threshold_grid[2], by = e2_threshold_grid[3])

  per_series_main <- list()
  per_series_grid <- list()
  per_series_deforced <- list()

  for (sid in names(events_per_series)) {
    events <- events_per_series[[sid]]
    ann <- annual_e2(events)
    if (nrow(ann) < 15L) next
    df_def <- gam_deforce(ann, k = gam_k, early_period = early_period)
    if (is.null(df_def)) next
    edf <- attr(df_def, "edf")

    df_def$series_id <- sid
    per_series_deforced[[sid]] <- df_def

    main <- pr_far_e2_one(df_def, e2_threshold_main, factual_period)
    boot_main <- bootstrap_pr_far(df_def, e2_threshold_main, factual_period, n_boot)
    per_series_main[[sid]] <- tibble::tibble(
      series_id = sid,
      gam_edf = edf,
      threshold = e2_threshold_main,
      n = main$n, x_factual = main$x_factual, x_counterfactual = main$x_counterfactual,
      pr = main$pr, pr_ci_lower = unname(boot_main$pr_ci[1]),
      pr_ci_upper = unname(boot_main$pr_ci[2]),
      far = main$far, far_ci_lower = unname(boot_main$far_ci[1]),
      far_ci_upper = unname(boot_main$far_ci[2])
    )

    grid <- threshold_sensitivity(df_def, thr_grid, factual_period, n_boot = max(500, n_boot %/% 5))
    grid$series_id <- sid
    per_series_grid[[sid]] <- grid
  }

  list(
    main = dplyr::bind_rows(per_series_main),
    grid = dplyr::bind_rows(per_series_grid),
    deforced = dplyr::bind_rows(per_series_deforced)
  )
}

#' GAM endpoint-flexibility sensitivity (reviewer Stage 2, 2.5): recompute the
#' main-threshold PR/FAR for every series under a set of alternative trend
#' specifications and report EDF alongside PR, so a reader can see whether the
#' headline PR is an artefact of how much freedom the smooth had at the
#' series' endpoint. "This is the most important robustness check in the paper."
run_gam_sensitivity_all <- function(events_per_series, e2_threshold_main,
                                    factual_period, early_period,
                                    k_grid = c(4, 6, 8), n_boot = 1000) {
  purrr::map_dfr(names(events_per_series), function(sid) {
    ann <- annual_e2(events_per_series[[sid]])
    if (nrow(ann) < 15L) return(tibble::tibble())

    variants <- c(
      purrr::map(k_grid, function(k) list(method = "gam", k = k,
                                          label = sprintf("gam_k%d", k))),
      list(list(method = "linear", k = NA, label = "linear"),
           list(method = "monotone", k = NA, label = "monotone"))
    )

    purrr::map_dfr(variants, function(v) {
      df_def <- gam_deforce_variant(ann, method = v$method, k = v$k %||% 8,
                                    early_period = early_period)
      if (is.null(df_def)) return(tibble::tibble())
      pf <- pr_far_e2_one(df_def, e2_threshold_main, factual_period)
      boot <- bootstrap_pr_far(df_def, e2_threshold_main, factual_period, n_boot)
      tibble::tibble(
        series_id = sid, method = v$label, edf = attr(df_def, "edf"),
        pr = pf$pr, pr_ci_lower = unname(boot$pr_ci[1]),
        pr_ci_upper = unname(boot$pr_ci[2]),
        far = pf$far, far_ci_lower = unname(boot$far_ci[1]),
        far_ci_upper = unname(boot$far_ci[2])
      )
    })
  })
}

write_event_attribution <- function(ea_result, paths) {
  for (p in paths) dir.create(dirname(p), recursive = TRUE, showWarnings = FALSE)
  readr::write_csv(ea_result$main, paths$main)
  readr::write_csv(ea_result$grid, paths$grid)
  readr::write_csv(ea_result$deforced, paths$deforced)
  paths
}
