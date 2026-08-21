library(tidyverse)
library(KFAS)

`%||%` <- function(a, b) if (is.null(a) || (length(a) == 1 && is.na(a))) b else a

#' Total Least Squares slope via SVD.
tls_slope <- function(x, y) {
  ok <- is.finite(x) & is.finite(y)
  x <- x[ok]; y <- y[ok]
  if (length(x) < 5) return(NA_real_)
  X <- scale(cbind(x, y), scale = FALSE)
  sv <- svd(X)
  v2 <- sv$v[, ncol(sv$v)]
  if (abs(v2[1]) < 1e-12) return(NA_real_)
  -v2[1] / v2[2]
}

#' TLS regression with circular block bootstrap CI.
tls_with_ci <- function(x, y, block_len = 4, n_boot = 1500, seed = 20260424) {
  beta <- tls_slope(x, y)
  set.seed(seed)
  n <- length(x)
  starts <- sample.int(n, n_boot, replace = TRUE)
  betas <- vapply(starts, function(s) {
    idx <- ((s - 1) + 0:(n - 1)) %% n + 1
    tls_slope(x[idx], y[idx])
  }, numeric(1))
  ci <- stats::quantile(betas, c(0.05, 0.95), na.rm = TRUE)
  list(beta = beta, ci_lower = unname(ci[1]), ci_upper = unname(ci[2]),
       n_boot = n_boot, n_finite = sum(is.finite(betas)))
}

#' Proxy Optimal Fingerprinting via smoothing-spline forced-signal extraction.
proxy_of <- function(years, values, df_spline = NULL, block_len = 4,
                     n_boot = 1000, seed = 20260424) {
  ok <- is.finite(values)
  yr <- years[ok]; v <- values[ok]
  if (length(yr) < 10) return(list(beta = NA_real_, ci_lower = NA, ci_upper = NA,
                                    detected = FALSE, n_boot = 0))
  spl <- if (is.null(df_spline)) stats::smooth.spline(yr, v) else
                                 stats::smooth.spline(yr, v, df = df_spline)
  forced <- stats::predict(spl, yr)$y

  obs_trend <- as.numeric(stats::coef(stats::lm(v ~ yr))[2])
  forced_trend <- as.numeric(stats::coef(stats::lm(forced ~ yr))[2])
  beta_pt <- obs_trend / forced_trend

  set.seed(seed)
  resid <- v - forced
  n <- length(resid)
  n_blocks <- ceiling(n / block_len)
  betas <- numeric(n_boot)
  for (b in seq_len(n_boot)) {
    starts <- sample.int(n - block_len + 1, n_blocks, replace = TRUE)
    boot_res <- unlist(lapply(starts, function(s) resid[s:(s + block_len - 1)]))
    boot_res <- boot_res[seq_len(n)]
    boot_v <- forced + boot_res
    bt <- as.numeric(stats::coef(stats::lm(boot_v ~ yr))[2])
    betas[b] <- bt / forced_trend
  }
  ci <- stats::quantile(betas, c(0.05, 0.95), na.rm = TRUE)
  list(
    beta = beta_pt,
    ci_lower = unname(ci[1]),
    ci_upper = unname(ci[2]),
    detected = (ci[1] > 0),
    forced_trend_per_year = forced_trend,
    n_boot = n_boot
  )
}

#' DLM scaling factor for one driver via KFAS state-space model.
#' KFAS formula DSL requires SSMtrend/SSMregression accessed without namespace
#' prefix (parser limitation), so we evaluate with the package attached.
#' `Q = 0` on the regression term (time-invariant gamma) and `Q = NA` on the
#' level (freely estimated) are both choices with consequences the reviewer
#' asked to be reported (Stage 2, 2.9): also returns the fitted level
#' variance Q and observation variance H, and their ratio, since the split
#' between gamma*driver and the random-walk level is governed by this ratio
#' and it was previously never surfaced.
dlm_one_driver <- function(y, x) {
  requireNamespace("KFAS", quietly = TRUE)
  ok <- is.finite(y) & is.finite(x)
  y2 <- y; y2[!ok] <- NA
  x2 <- x; x2[!ok] <- 0
  fit <- KFAS::SSModel(y2 ~ SSMtrend(1, Q = NA) + SSMregression(~ x2, Q = 0),
                       H = NA)
  init <- log(stats::var(y2, na.rm = TRUE) + 1e-6)
  fit <- KFAS::fitSSM(fit, inits = c(init, init))
  kfs <- KFAS::KFS(fit$model, smoothing = c("state"))
  coef_idx <- which(colnames(kfs$alphahat) == "x2")
  if (length(coef_idx) == 0) return(list(gamma = NA_real_, ci_lower = NA, ci_upper = NA))
  gamma_t <- kfs$alphahat[, coef_idx]
  V_t <- kfs$V[coef_idx, coef_idx, ]
  gamma <- gamma_t[length(gamma_t)]
  se    <- sqrt(V_t[length(V_t)])

  level_idx <- which(rownames(fit$model$T) == "level")
  q_level <- if (length(level_idx) == 1) fit$model$Q[level_idx, level_idx, 1] else NA_real_
  h_obs <- fit$model$H[1, 1, 1]

  list(
    gamma = as.numeric(gamma),
    ci_lower = as.numeric(gamma - 1.645 * se),
    ci_upper = as.numeric(gamma + 1.645 * se),
    se = as.numeric(se),
    q_level = as.numeric(q_level),
    h_obs = as.numeric(h_obs),
    q_over_h = as.numeric(q_level / h_obs)
  )
}

#' DLM without the latent level (reviewer Stage 2, 2.9 sensitivity): a plain
#' regression on the driver plus observation noise, no random-walk term to
#' absorb confounded slow trends. If gamma barely moves relative to the
#' headline, the random-walk level and the driver are not strongly
#' collinear; if it moves a lot, they are, and the headline gamma should be
#' read as conditional on that separation being trustworthy.
dlm_one_driver_no_level <- function(y, x) {
  requireNamespace("KFAS", quietly = TRUE)
  ok <- is.finite(y) & is.finite(x)
  y2 <- y; y2[!ok] <- NA
  x2 <- x; x2[!ok] <- 0
  fit <- tryCatch(
    KFAS::SSModel(y2 ~ SSMregression(~ x2, Q = 0), H = NA),
    error = function(e) NULL
  )
  if (is.null(fit)) return(list(gamma = NA_real_, ci_lower = NA, ci_upper = NA))
  init <- log(stats::var(y2, na.rm = TRUE) + 1e-6)
  fit <- tryCatch(
    KFAS::fitSSM(fit, inits = init, method = "BFGS"),
    error = function(e) NULL
  )
  if (is.null(fit)) return(list(gamma = NA_real_, ci_lower = NA, ci_upper = NA))
  kfs <- KFAS::KFS(fit$model, smoothing = c("state"))
  coef_idx <- which(colnames(kfs$alphahat) == "x2")
  if (length(coef_idx) == 0) return(list(gamma = NA_real_, ci_lower = NA, ci_upper = NA))
  gamma_t <- kfs$alphahat[, coef_idx]
  V_t <- kfs$V[coef_idx, coef_idx, ]
  gamma <- gamma_t[length(gamma_t)]
  se <- sqrt(V_t[length(V_t)])
  list(
    gamma = as.numeric(gamma),
    ci_lower = as.numeric(gamma - 1.645 * se),
    ci_upper = as.numeric(gamma + 1.645 * se),
    se = as.numeric(se)
  )
}

#' DLM with the level's Q FIXED at `q_over_h * H` rather than estimated by
#' ML (reviewer Stage 2, 2.9 sensitivity): `h_obs` is normally taken from the
#' headline fit (`dlm_one_driver()`'s `h_obs`) so the grid varies only the
#' level/noise split, not the overall noise scale. No further optimisation
#' is needed - both variances are fixed, so this is exact Kalman smoothing
#' at a specified operating point rather than a fit.
dlm_one_driver_fixed_qr <- function(y, x, q_over_h, h_obs) {
  requireNamespace("KFAS", quietly = TRUE)
  ok <- is.finite(y) & is.finite(x)
  y2 <- y; y2[!ok] <- NA
  x2 <- x; x2[!ok] <- 0
  q_fixed <- q_over_h * h_obs
  model <- tryCatch(
    KFAS::SSModel(y2 ~ SSMtrend(1, Q = q_fixed) + SSMregression(~ x2, Q = 0), H = h_obs),
    error = function(e) NULL
  )
  if (is.null(model)) return(list(gamma = NA_real_))
  kfs <- KFAS::KFS(model, smoothing = c("state"))
  coef_idx <- which(colnames(kfs$alphahat) == "x2")
  if (length(coef_idx) == 0) return(list(gamma = NA_real_))
  gamma_t <- kfs$alphahat[, coef_idx]
  list(gamma = as.numeric(gamma_t[length(gamma_t)]))
}

#' Run DLM for all (series × driver) combinations on annual data.
run_dlm_all <- function(annual_temp_table, drivers) {
  combos <- expand.grid(
    series_id = unique(annual_temp_table$series_id),
    driver = names(drivers),
    stringsAsFactors = FALSE
  )
  purrr::pmap_dfr(combos, function(series_id, driver) {
    sub <- annual_temp_table |> dplyr::filter(.data$series_id == !!series_id)
    drv <- drivers[[driver]]
    j <- dplyr::inner_join(sub, drv, by = "year")
    res <- dlm_one_driver(j$mean_temp_c, j$value)
    tibble::tibble(
      series_id = series_id, driver = driver,
      gamma = res$gamma, ci_lower = res$ci_lower, ci_upper = res$ci_upper,
      detected = res$ci_lower > 0
    )
  })
}

#' DLM identifiability sensitivity on the annual series (reviewer Stage 2,
#' 2.9): for each (series x driver), report the headline gamma alongside (i)
#' gamma with no latent level at all, and (ii) gamma across a grid of FIXED
#' Q/H ratios (rather than the ML-estimated Q), holding H at the headline's
#' estimate so only the level/noise split varies. Large movement in gamma
#' across this grid means the random-walk level and the driver are
#' near-collinear over the 75-year record and the headline gamma should be
#' read as conditional on the ML Q/H split being trustworthy.
run_dlm_qr_sensitivity_all <- function(annual_temp_table, drivers,
                                       q_over_h_grid = c(0.01, 0.1, 1, 10, 100)) {
  combos <- expand.grid(
    series_id = unique(annual_temp_table$series_id),
    driver = names(drivers),
    stringsAsFactors = FALSE
  )
  summary_rows <- list()
  grid_rows_all <- list()
  for (i in seq_len(nrow(combos))) {
    series_id <- combos$series_id[i]; driver <- combos$driver[i]
    sub <- annual_temp_table |> dplyr::filter(.data$series_id == !!series_id)
    drv <- drivers[[driver]]
    j <- dplyr::inner_join(sub, drv, by = "year")

    headline <- dlm_one_driver(j$mean_temp_c, j$value)
    no_level <- dlm_one_driver_no_level(j$mean_temp_c, j$value)

    summary_rows[[length(summary_rows) + 1L]] <- tibble::tibble(
      series_id = series_id, driver = driver,
      gamma_headline = headline$gamma,
      q_level = headline$q_level, h_obs = headline$h_obs, q_over_h_ml = headline$q_over_h,
      gamma_no_level = no_level$gamma
    )

    grid_rows_all[[length(grid_rows_all) + 1L]] <- purrr::map_dfr(q_over_h_grid, function(r) {
      g <- dlm_one_driver_fixed_qr(j$mean_temp_c, j$value, q_over_h = r, h_obs = headline$h_obs)
      tibble::tibble(series_id = series_id, driver = driver,
                     q_over_h_fixed = r, gamma_fixed_qr = g$gamma)
    })
  }
  list(summary = dplyr::bind_rows(summary_rows), grid = dplyr::bind_rows(grid_rows_all))
}

#' Run TLS for all (series × driver) combinations.
run_tls_all <- function(annual_temp_table, drivers, block_len = 4, n_boot = 1500) {
  combos <- expand.grid(
    series_id = unique(annual_temp_table$series_id),
    driver = names(drivers),
    stringsAsFactors = FALSE
  )
  purrr::pmap_dfr(combos, function(series_id, driver) {
    sub <- annual_temp_table |> dplyr::filter(.data$series_id == !!series_id)
    drv <- drivers[[driver]]
    j <- dplyr::inner_join(sub, drv, by = "year")
    res <- tls_with_ci(j$value, j$mean_temp_c, block_len = block_len, n_boot = n_boot)
    tibble::tibble(
      series_id = series_id, driver = driver,
      beta = res$beta, ci_lower = res$ci_lower, ci_upper = res$ci_upper,
      detected = res$ci_lower > 0
    )
  })
}

#' Run Proxy-OF for each series.
run_of_all <- function(annual_temp_table, df_spline = NULL,
                       block_len = 4, n_boot = 1000) {
  series_ids <- unique(annual_temp_table$series_id)
  purrr::map_dfr(series_ids, function(sid) {
    sub <- annual_temp_table |> dplyr::filter(.data$series_id == !!sid) |>
           dplyr::arrange(.data$year)
    res <- proxy_of(sub$year, sub$mean_temp_c, df_spline = df_spline,
                    block_len = block_len, n_boot = n_boot)
    tibble::tibble(
      series_id = sid,
      beta = res$beta, ci_lower = res$ci_lower, ci_upper = res$ci_upper,
      detected = res$detected,
      forced_trend_per_year = res$forced_trend_per_year
    )
  })
}

write_fingerprinting_outputs <- function(dlm_df, tls_df, of_df, paths) {
  for (p in paths) dir.create(dirname(p), recursive = TRUE, showWarnings = FALSE)
  readr::write_csv(dlm_df, paths$dlm)
  readr::write_csv(tls_df, paths$tls)
  readr::write_csv(of_df,  paths$of)
  paths
}
