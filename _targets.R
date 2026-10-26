library(targets)
library(tarchetypes)

tar_option_set(
  packages = c("tidyverse", "lubridate", "yaml", "here",
               "changepoint", "strucchange", "boot", "jsonlite", "KFAS",
               "heatwaveR", "extRemes", "evd", "mgcv", "patchwork"),
  format = "rds"
)

source("R/00_data_prep.R")
source("R/data_qc.R")
source("R/seasonal_means.R")
source("R/06_changepoint.R")
source("R/01_toe.R")
source("R/numbers_io.R")
source("R/annual_means.R")
source("R/02_fingerprinting.R")
source("R/02_fingerprinting_seasonal.R")
source("R/02_counterfactual.R")
source("R/03_probabilistic.R")
source("R/03_mhw_detection.R")
source("R/03_mhw_attribution.R")
source("R/05_eva.R")
source("R/04_event_attribution.R")
source("R/figures_theme.R")
source("R/fig_01_toe.R")
source("R/fig_02_fingerprinting.R")
source("R/fig_03_mhw_risk.R")
source("R/fig_04_event_attribution.R")
source("R/fig_05_record_shattering.R")
source("R/inject_numbers.R")

# --- Sources --------------------------------------------------------------
# Authoritative source paths (identified during Task 7 audit). Relative to
# the repo root via here::here() so this resolves on any machine that has
# cloned the repo, rather than one machine's absolute path.
SRC_TEMP <- here::here("final_analyses", "consolidated_optimal_fingerprinting_temperature", "mhw_temp_climate_att_analysis_daily.csv")
SRC_DRIVERS <- here::here("final_analyses", "consolidated_optimal_fingerprinting_temperature", "ClimateDrivers_GMST_AMO_NAO_1950_2024_long_CLEAN.csv")

list(
  # --- Config -------------------------------------------------------------
  tar_target(parameters_file, here::here("config", "parameters.yml"), format = "file"),
  tar_target(series_file, here::here("config", "series.yml"), format = "file"),
  tar_target(parameters, yaml::read_yaml(parameters_file)),
  tar_target(series_config, yaml::read_yaml(series_file)),

  # --- Source registration ------------------------------------------------
  tar_target(src_temp_file, SRC_TEMP, format = "file"),
  tar_target(src_drivers_file, SRC_DRIVERS, format = "file"),

  # --- Per-series canonical temperature builds ----------------------------
  tar_target(
    sd22_surface_raw,
    load_temperature_series(src_temp_file, subdivision = 22, depth = "surface")
  ),
  tar_target(
    sd22_surface,
    pad_to_continuous_daily(
      sd22_surface_raw,
      series_config$date_range$start,
      series_config$date_range$end
    )
  ),
  tar_target(
    sd22_surface_csv,
    write_canonical_temp(sd22_surface, here::here("data", "raw", "temperature", "sd22_surface.csv")),
    format = "file"
  ),

  tar_target(
    sd22_bottom_raw,
    load_temperature_series(src_temp_file, subdivision = 22, depth = "bottom")
  ),
  tar_target(
    sd22_bottom,
    pad_to_continuous_daily(
      sd22_bottom_raw,
      series_config$date_range$start,
      series_config$date_range$end
    )
  ),
  tar_target(
    sd22_bottom_csv,
    write_canonical_temp(sd22_bottom, here::here("data", "raw", "temperature", "sd22_bottom.csv")),
    format = "file"
  ),

  tar_target(
    sd24_surface_raw,
    load_temperature_series(src_temp_file, subdivision = 24, depth = "surface")
  ),
  tar_target(
    sd24_surface,
    pad_to_continuous_daily(
      sd24_surface_raw,
      series_config$date_range$start,
      series_config$date_range$end
    )
  ),
  tar_target(
    sd24_surface_csv,
    write_canonical_temp(sd24_surface, here::here("data", "raw", "temperature", "sd24_surface.csv")),
    format = "file"
  ),

  tar_target(
    sd24_bottom_raw,
    load_temperature_series(src_temp_file, subdivision = 24, depth = "bottom")
  ),
  tar_target(
    sd24_bottom,
    pad_to_continuous_daily(
      sd24_bottom_raw,
      series_config$date_range$start,
      series_config$date_range$end
    )
  ),
  tar_target(
    sd24_bottom_csv,
    write_canonical_temp(sd24_bottom, here::here("data", "raw", "temperature", "sd24_bottom.csv")),
    format = "file"
  ),

  # --- QC for temperature series -----------------------------------------
  tar_target(
    qc_sd22_surface,
    qc_temperature_series(sd22_surface, series_config$qc, series_config$date_range)
  ),
  tar_target(
    qc_sd22_bottom,
    qc_temperature_series(sd22_bottom, series_config$qc, series_config$date_range)
  ),
  tar_target(
    qc_sd24_surface,
    qc_temperature_series(sd24_surface, series_config$qc, series_config$date_range)
  ),
  tar_target(
    qc_sd24_bottom,
    qc_temperature_series(sd24_bottom, series_config$qc, series_config$date_range)
  ),
  tar_target(
    qc_summary,
    dplyr::bind_rows(
      qc_sd22_surface |> dplyr::mutate(series = "sd22_surface", .before = 1),
      qc_sd22_bottom  |> dplyr::mutate(series = "sd22_bottom",  .before = 1),
      qc_sd24_surface |> dplyr::mutate(series = "sd24_surface", .before = 1),
      qc_sd24_bottom  |> dplyr::mutate(series = "sd24_bottom",  .before = 1)
    )
  ),

  # --- Driver indices ----------------------------------------------------
  tar_target(gmst_monthly, load_driver_index(src_drivers_file, "GMST")),
  tar_target(
    gmst_monthly_csv,
    write_canonical_driver(gmst_monthly, here::here("data", "raw", "drivers", "gmst_monthly.csv")),
    format = "file"
  ),

  tar_target(nao_monthly, load_driver_index(src_drivers_file, "NAO")),
  tar_target(
    nao_monthly_csv,
    write_canonical_driver(nao_monthly, here::here("data", "raw", "drivers", "nao_monthly.csv")),
    format = "file"
  ),

  tar_target(amo_monthly, load_driver_index(src_drivers_file, "AMO")),
  tar_target(
    amo_monthly_csv,
    write_canonical_driver(amo_monthly, here::here("data", "raw", "drivers", "amo_monthly.csv")),
    format = "file"
  ),

  # --- Provenance + QC report --------------------------------------------
  tar_target(provenance_file,
             here::here("outputs", "tables", "data_provenance.csv"),
             format = "file"),
  tar_target(
    qc_report,
    {
      source(here::here("R", "render_qc_report.R"))
      render_qc_report(
        qc_summary,
        provenance_file,
        here::here("outputs", "reports", "data_qc_report.md")
      )
    },
    format = "file"
  ),

  # --- Seasonal means ----------------------------------------------------
  tar_target(seasonal_sd22_surface,
             seasonal_means(sd22_surface) |> dplyr::mutate(series_id = "sd22_surface", .before = 1)),
  tar_target(seasonal_sd22_bottom,
             seasonal_means(sd22_bottom)  |> dplyr::mutate(series_id = "sd22_bottom",  .before = 1)),
  tar_target(seasonal_sd24_surface,
             seasonal_means(sd24_surface) |> dplyr::mutate(series_id = "sd24_surface", .before = 1)),
  tar_target(seasonal_sd24_bottom,
             seasonal_means(sd24_bottom)  |> dplyr::mutate(series_id = "sd24_bottom",  .before = 1)),

  tar_target(
    seasonal_means_table,
    dplyr::bind_rows(seasonal_sd22_surface, seasonal_sd22_bottom,
                     seasonal_sd24_surface, seasonal_sd24_bottom)
  ),
  tar_target(
    seasonal_means_csv,
    {
      dir.create(here::here("outputs", "tables"), recursive = TRUE, showWarnings = FALSE)
      readr::write_csv(seasonal_means_table, here::here("outputs", "tables", "seasonal_means.csv"))
      here::here("outputs", "tables", "seasonal_means.csv")
    },
    format = "file"
  ),

  # --- Changepoint detection ---------------------------------------------
  tar_target(
    changepoint_all,
    detect_changepoints_all(seasonal_means_table, min_segment_length = 5L)
  ),
  tar_target(
    changepoint_consensus_table,
    consensus_changepoints(changepoint_all, agreement_window = 2L)
  ),
  tar_target(
    changepoint_outputs,
    write_changepoint_outputs(
      changepoint_all,
      changepoint_consensus_table,
      here::here("outputs", "tables", "changepoint_summary.csv"),
      here::here("outputs", "tables", "changepoint_consensus.csv")
    )
  ),

  # --- Time of Emergence (3 baselines) ------------------------------------
  tar_target(
    toe_primary,
    run_toe_all(seasonal_means_table,
                parameters$baselines$primary,
                parameters$toe)
  ),
  tar_target(
    toe_recent,
    run_toe_all(seasonal_means_table,
                parameters$baselines$recent,
                parameters$toe)
  ),
  tar_target(
    toe_wmo,
    run_toe_all(seasonal_means_table,
                parameters$baselines$wmo,
                parameters$toe)
  ),
  tar_target(
    toe_primary_csv,
    write_toe_results(toe_primary, here::here("outputs", "tables", "toe_results_primary.csv")),
    format = "file"
  ),
  tar_target(
    toe_table1_csv,
    write_toe_table1_display(toe_primary, parameters$toe$bootstrap_n,
                             here::here("outputs", "tables", "toe_table1_display.csv")),
    format = "file"
  ),
  tar_target(
    toe_recent_csv,
    write_toe_results(toe_recent, here::here("outputs", "tables", "toe_results_recent.csv")),
    format = "file"
  ),
  tar_target(
    toe_wmo_csv,
    write_toe_results(toe_wmo, here::here("outputs", "tables", "toe_results_wmo.csv")),
    format = "file"
  ),
  tar_target(
    snr_summary_csv,
    {
      out <- toe_primary |>
        dplyr::transmute(.data$series_id, .data$season, .data$snr,
                         .data$baseline_mean, .data$baseline_sd)
      readr::write_csv(out, here::here("outputs", "tables", "snr_summary.csv"))
      here::here("outputs", "tables", "snr_summary.csv")
    },
    format = "file"
  ),

  # --- ToE baseline restructuring (reviewer Stage 1) ----------------------
  # Restored conservative baseline (Task 1). 1986-2010 ("recent") is kept for the
  # MHW detection climatology and the shifting-baseline diagnostic below, but is no
  # longer treated as a ToE reference candidate (Problem B: it postdates the 1988
  # regime shift and contains several of the ToE dates it would be used to detect).
  tar_target(
    toe_conservative,
    run_toe_all(seasonal_means_table,
                parameters$baselines$conservative,
                parameters$toe)
  ),
  tar_target(
    toe_conservative_csv,
    write_toe_results(toe_conservative, here::here("outputs", "tables", "toe_results_conservative.csv")),
    format = "file"
  ),

  # Baseline-length sensitivity (Task 3): end year fixed at 1985, start year varies.
  tar_target(
    toe_length_sensitivity,
    purrr::map_dfr(parameters$baselines$length_sensitivity, function(w) {
      run_toe_all(seasonal_means_table, w, parameters$toe) |>
        dplyr::mutate(baseline_length_years = w[2] - w[1] + 1L, .after = "season")
    })
  ),
  tar_target(
    toe_length_sensitivity_csv,
    {
      readr::write_csv(toe_length_sensitivity,
                       here::here("outputs", "tables", "toe_length_sensitivity.csv"))
      here::here("outputs", "tables", "toe_length_sensitivity.csv")
    },
    format = "file"
  ),

  # Mu/sigma decoupling (Task 2): mu from the primary pre-warming baseline, sigma
  # from the recent (1986-2010) window - tests whether a recent-window sigma changes
  # ToE conclusions without contaminating the reference level.
  tar_target(
    toe_musigma_sensitivity,
    run_toe_all(seasonal_means_table,
                parameters$baselines$primary,
                parameters$toe,
                sigma_baseline_window = parameters$baselines$recent)
  ),
  tar_target(
    toe_musigma_sensitivity_csv,
    {
      readr::write_csv(toe_musigma_sensitivity,
                       here::here("outputs", "tables", "toe_musigma_sensitivity.csv"))
      here::here("outputs", "tables", "toe_musigma_sensitivity.csv")
    },
    format = "file"
  ),

  # Continuous baseline end-year sweep (Tasks 5 & 6): replaces Fig. 1d's three
  # discrete columns with ToE as a function of baseline end-year, start fixed at 1950.
  tar_target(
    toe_endyear_sweep,
    run_toe_sweep(seasonal_means_table,
                  parameters$baselines$primary[1],  # fixed start year (1950)
                  parameters$baselines$endyear_sweep_start:parameters$baselines$endyear_sweep_end,
                  parameters$toe)
  ),
  tar_target(
    toe_endyear_sweep_csv,
    {
      readr::write_csv(toe_endyear_sweep,
                       here::here("outputs", "tables", "toe_endyear_sweep.csv"))
      here::here("outputs", "tables", "toe_endyear_sweep.csv")
    },
    format = "file"
  ),

  # Sigma per baseline window (Task 4) - one row per series x season, one column per
  # window, for Extended Data Table 6.
  tar_target(
    sigma_by_window,
    {
      tag <- function(df, label) df |> dplyr::transmute(.data$series_id, .data$season,
                                                          baseline = label,
                                                          baseline_sd = .data$baseline_sd)
      dplyr::bind_rows(
        tag(toe_conservative, "1950-1980 (conservative, 31 yr)"),
        tag(toe_primary, "1950-1985 (primary, 36 yr)"),
        tag(toe_length_sensitivity |> dplyr::filter(.data$baseline_length_years == 30),
            "1956-1985 (30 yr)"),
        tag(toe_length_sensitivity |> dplyr::filter(.data$baseline_length_years == 20),
            "1966-1985 (20 yr)"),
        tag(toe_wmo, "1961-1990 (WMO)"),
        tag(toe_recent, "1986-2010 (recent, not a ToE reference)")
      ) |>
        tidyr::pivot_wider(names_from = "baseline", values_from = "baseline_sd")
    }
  ),
  tar_target(
    sigma_by_window_csv,
    {
      readr::write_csv(sigma_by_window, here::here("outputs", "tables", "sigma_by_window.csv"))
      here::here("outputs", "tables", "sigma_by_window.csv")
    },
    format = "file"
  ),

  # Shifting-baseline diagnostic (relocation item): how far has the reference frame
  # itself moved between the pre-warming primary baseline and the recent window.
  tar_target(
    shifting_baseline_diagnostic,
    toe_primary |>
      dplyr::select(.data$series_id, .data$season,
                    primary_mean = .data$baseline_mean, primary_sd = .data$baseline_sd) |>
      dplyr::left_join(
        toe_recent |>
          dplyr::select(.data$series_id, .data$season,
                        recent_mean = .data$baseline_mean, recent_sd = .data$baseline_sd),
        by = c("series_id", "season")
      ) |>
      dplyr::mutate(
        mean_shift = .data$recent_mean - .data$primary_mean,
        sd_ratio_recent_over_primary = .data$recent_sd / .data$primary_sd
      )
  ),
  tar_target(
    shifting_baseline_diagnostic_csv,
    {
      readr::write_csv(shifting_baseline_diagnostic,
                       here::here("outputs", "tables", "shifting_baseline_diagnostic.csv"))
      here::here("outputs", "tables", "shifting_baseline_diagnostic.csv")
    },
    format = "file"
  ),

  # --- Numbers manifest ---------------------------------------------------
  tar_target(
    numbers_phase2,
    {
      updates <- list()
      for (i in seq_len(nrow(toe_primary))) {
        row <- toe_primary[i, ]
        prefix <- sprintf("toe.primary.%s.%s", row$series_id, tolower(row$season))
        updates[[paste0(prefix, ".year")]] <- row$toe_year
        updates[[paste0(prefix, ".ci_lower")]] <- row$ci_lower
        updates[[paste0(prefix, ".ci_upper")]] <- row$ci_upper
        updates[[paste0(prefix, ".snr")]] <- row$snr
      }
      updates[["toe.primary.range_min"]] <- min(toe_primary$toe_year, na.rm = TRUE)
      updates[["toe.primary.range_max"]] <- max(toe_primary$toe_year, na.rm = TRUE)
      updates[["snr.primary.range_min"]] <- min(toe_primary$snr, na.rm = TRUE)
      updates[["snr.primary.range_max"]] <- max(toe_primary$snr, na.rm = TRUE)
      updates[["toe.primary.n_emerged"]] <- sum(!is.na(toe_primary$toe_year))
      updates[["toe.primary.n_total"]] <- nrow(toe_primary)

      # Bootstrap-interval width and the share of replicates that emerged by 2024
      # (replicates that never emerge are dropped from the interval; see Table 1).
      em <- toe_primary[!is.na(toe_primary$toe_year) & !is.na(toe_primary$ci_lower), ]
      ci_w <- em$ci_upper - em$ci_lower
      updates[["toe.primary.ci_width_min"]] <- min(ci_w)
      updates[["toe.primary.ci_width_max"]] <- max(ci_w)
      updates[["toe.primary.ci_width_median"]] <- stats::median(ci_w)
      sd24b_son <- toe_primary[toe_primary$series_id == "sd24_bottom" & toe_primary$season == "SON", ]
      updates[["toe.primary.sd24_bottom.son.pct_emerged"]] <-
        round(100 * sd24b_son$n_bootstrap_emerged / parameters$toe$bootstrap_n, 0)

      # --- ToE permanence (reviewer Stage 2, Task 2.1) ----------------------
      emerged <- toe_primary[!is.na(toe_primary$toe_year), ]
      updates[["toe.primary.n_permanent"]] <- sum(emerged$permanent, na.rm = TRUE)
      updates[["toe.primary.n_emerged_not_permanent"]] <- sum(!emerged$permanent, na.rm = TRUE)
      non_perm <- emerged[!emerged$permanent, ]
      updates[["toe.primary.non_permanent_combos"]] <- if (nrow(non_perm) == 0) {
        "none"
      } else {
        paste(sprintf("%s %s", non_perm$series_id, non_perm$season), collapse = ", ")
      }

      # --- Baseline restructuring (reviewer Stage 1) ------------------------
      updates[["toe.conservative.n_emerged"]] <- sum(!is.na(toe_conservative$toe_year))
      updates[["toe.conservative.n_total"]] <- nrow(toe_conservative)
      updates[["toe.conservative.range_min"]] <- min(toe_conservative$toe_year, na.rm = TRUE)
      updates[["toe.conservative.range_max"]] <- max(toe_conservative$toe_year, na.rm = TRUE)

      shift_cons <- merge(toe_primary[, c("series_id", "season", "toe_year")],
                          toe_conservative[, c("series_id", "season", "toe_year")],
                          by = c("series_id", "season"), suffixes = c("_primary", "_conservative"))
      updates[["toe.baseline_shift.primary_vs_conservative.median_years"]] <-
        median(shift_cons$toe_year_conservative - shift_cons$toe_year_primary, na.rm = TRUE)
      shift_wmo <- merge(toe_primary[, c("series_id", "season", "toe_year")],
                         toe_wmo[, c("series_id", "season", "toe_year")],
                         by = c("series_id", "season"), suffixes = c("_primary", "_wmo"))
      updates[["toe.baseline_shift.primary_vs_wmo.median_years"]] <-
        median(shift_wmo$toe_year_wmo - shift_wmo$toe_year_primary, na.rm = TRUE)

      updates[["toe.length_sensitivity.n_emerged_36yr"]] <-
        sum(!is.na(toe_length_sensitivity$toe_year[toe_length_sensitivity$baseline_length_years == 36]))
      updates[["toe.length_sensitivity.n_emerged_30yr"]] <-
        sum(!is.na(toe_length_sensitivity$toe_year[toe_length_sensitivity$baseline_length_years == 30]))
      updates[["toe.length_sensitivity.n_emerged_20yr"]] <-
        sum(!is.na(toe_length_sensitivity$toe_year[toe_length_sensitivity$baseline_length_years == 20]))

      musigma_delta <- toe_musigma_sensitivity$baseline_sd / toe_primary$baseline_sd
      updates[["toe.musigma_sensitivity.sigma_ratio_recent_over_primary.range_min"]] <- min(musigma_delta, na.rm = TRUE)
      updates[["toe.musigma_sensitivity.sigma_ratio_recent_over_primary.range_max"]] <- max(musigma_delta, na.rm = TRUE)
      updates[["toe.musigma_sensitivity.n_emerged"]] <- sum(!is.na(toe_musigma_sensitivity$toe_year))
      updates[["toe.musigma_sensitivity.n_toe_year_changed"]] <-
        sum(toe_musigma_sensitivity$toe_year != toe_primary$toe_year, na.rm = TRUE)

      updates[["toe.endyear_sweep.n_emerged_at_1975"]] <-
        sum(!is.na(toe_endyear_sweep$toe_year[toe_endyear_sweep$baseline_end == 1975]))
      updates[["toe.endyear_sweep.n_emerged_at_1995"]] <-
        sum(!is.na(toe_endyear_sweep$toe_year[toe_endyear_sweep$baseline_end == 1995]))

      sigma_cols <- setdiff(names(sigma_by_window), c("series_id", "season"))
      sigma_vals <- unlist(sigma_by_window[, sigma_cols])
      updates[["toe.sigma_by_window.range_min"]] <- min(sigma_vals, na.rm = TRUE)
      updates[["toe.sigma_by_window.range_max"]] <- max(sigma_vals, na.rm = TRUE)

      updates[["toe.shifting_baseline.sd_ratio.range_min"]] <-
        min(shifting_baseline_diagnostic$sd_ratio_recent_over_primary, na.rm = TRUE)
      updates[["toe.shifting_baseline.sd_ratio.range_max"]] <-
        max(shifting_baseline_diagnostic$sd_ratio_recent_over_primary, na.rm = TRUE)
      updates[["toe.shifting_baseline.mean_shift.range_min"]] <-
        min(shifting_baseline_diagnostic$mean_shift, na.rm = TRUE)
      updates[["toe.shifting_baseline.mean_shift.range_max"]] <-
        max(shifting_baseline_diagnostic$mean_shift, na.rm = TRUE)

      update_numbers(updates)
    },
    format = "file"
  ),

  # --- Annual means (for fingerprinting) ---------------------------------
  tar_target(annual_sd22_surface,
             annual_means(sd22_surface) |> dplyr::mutate(series_id = "sd22_surface", .before = 1)),
  tar_target(annual_sd22_bottom,
             annual_means(sd22_bottom)  |> dplyr::mutate(series_id = "sd22_bottom",  .before = 1)),
  tar_target(annual_sd24_surface,
             annual_means(sd24_surface) |> dplyr::mutate(series_id = "sd24_surface", .before = 1)),
  tar_target(annual_sd24_bottom,
             annual_means(sd24_bottom)  |> dplyr::mutate(series_id = "sd24_bottom",  .before = 1)),
  tar_target(
    annual_temp_table,
    dplyr::bind_rows(annual_sd22_surface, annual_sd22_bottom,
                     annual_sd24_surface, annual_sd24_bottom)
  ),
  tar_target(
    annual_means_csv,
    {
      readr::write_csv(annual_temp_table, here::here("outputs", "tables", "annual_means.csv"))
      here::here("outputs", "tables", "annual_means.csv")
    },
    format = "file"
  ),
  tar_target(annual_gmst, annual_driver(gmst_monthly)),
  tar_target(annual_nao,  annual_driver(nao_monthly)),
  tar_target(annual_amo,  annual_driver(amo_monthly)),
  tar_target(driver_list,
             list(GMST = annual_gmst, NAO = annual_nao, AMO = annual_amo)),

  # --- Fingerprinting (DLM headline; TLS + OF as sensitivity) ------------
  tar_target(fp_dlm, run_dlm_all(annual_temp_table, driver_list)),
  tar_target(fp_tls, run_tls_all(annual_temp_table, driver_list,
                                  block_len = 4, n_boot = 1500)),
  tar_target(fp_of,  run_of_all(annual_temp_table, n_boot = 1000)),
  tar_target(
    fingerprinting_csvs,
    write_fingerprinting_outputs(
      fp_dlm, fp_tls, fp_of,
      list(dlm = here::here("outputs", "tables", "fingerprinting_dlm.csv"),
           tls = here::here("outputs", "tables", "fingerprinting_tls.csv"),
           of  = here::here("outputs", "tables", "fingerprinting_of.csv"))
    )
  ),

  # --- Seasonal DLM with lag optimization (HEADLINE) ---------------------
  tar_target(seasonal_gmst, seasonal_driver_means(gmst_monthly)),
  tar_target(seasonal_nao,  seasonal_driver_means(nao_monthly)),
  tar_target(seasonal_amo,  seasonal_driver_means(amo_monthly)),
  tar_target(seasonal_drivers,
             list(GMST = seasonal_gmst, NAO = seasonal_nao, AMO = seasonal_amo)),
  tar_target(
    fp_dlm_seasonal,
    run_dlm_seasonal_all(
      seasonal_means_table,
      seasonal_drivers,
      lag_grids = list(
        GMST = parameters$fingerprinting$tls$nao_lag_search[1]:parameters$fingerprinting$tls$nao_lag_search[2],
        NAO  = parameters$fingerprinting$tls$nao_lag_search[1]:parameters$fingerprinting$tls$nao_lag_search[2],
        AMO  = parameters$fingerprinting$tls$amo_lag_search[1]:parameters$fingerprinting$tls$amo_lag_search[2]
      )
    )
  ),
  tar_target(
    fp_dlm_seasonal_summary,
    summarise_seasonal_to_series(fp_dlm_seasonal)
  ),
  tar_target(
    fp_dlm_seasonal_csv,
    {
      readr::write_csv(fp_dlm_seasonal, here::here("outputs", "tables", "fingerprinting_dlm_seasonal.csv"))
      readr::write_csv(fp_dlm_seasonal_summary, here::here("outputs", "tables", "fingerprinting_dlm_seasonal_summary.csv"))
      here::here("outputs", "tables", "fingerprinting_dlm_seasonal.csv")
    },
    format = "file"
  ),

  # Fixed-lag sensitivity (reviewer Stage 2, Task 2.8): NAO lag 1, AMO lag 3
  # (physically motivated), vs. the RMSE-searched headline lag above.
  tar_target(
    fp_dlm_seasonal_fixed_lag,
    run_dlm_seasonal_fixed_lag(seasonal_means_table, seasonal_drivers,
                               fixed_lags = list(NAO = 1L, AMO = 3L))
  ),
  tar_target(
    fp_dlm_seasonal_fixed_lag_csv,
    {
      readr::write_csv(fp_dlm_seasonal_fixed_lag,
                       here::here("outputs", "tables", "fingerprinting_dlm_seasonal_fixed_lag.csv"))
      here::here("outputs", "tables", "fingerprinting_dlm_seasonal_fixed_lag.csv")
    },
    format = "file"
  ),

  # DLM identifiability sensitivity (reviewer Stage 2, Task 2.9): reported on
  # the annual series (fp_dlm's combinations) since it doesn't need the
  # seasonal lag-search machinery - no-level fit + fixed Q/H grid per
  # (series x driver).
  tar_target(
    fp_dlm_qr_sensitivity,
    run_dlm_qr_sensitivity_all(annual_temp_table, driver_list,
                               q_over_h_grid = c(0.01, 0.1, 1, 10, 100))
  ),
  tar_target(
    fp_dlm_qr_sensitivity_csv,
    {
      readr::write_csv(fp_dlm_qr_sensitivity$summary,
                       here::here("outputs", "tables", "fingerprinting_dlm_qr_summary.csv"))
      readr::write_csv(fp_dlm_qr_sensitivity$grid,
                       here::here("outputs", "tables", "fingerprinting_dlm_qr_grid.csv"))
      here::here("outputs", "tables", "fingerprinting_dlm_qr_summary.csv")
    },
    format = "file"
  ),

  # --- Counterfactual reconstruction (GMST + AMO via DLM coeffs) ---------
  tar_target(
    daily_gmst,
    monthly_to_daily(gmst_monthly,
                     series_config$date_range$start,
                     series_config$date_range$end)
  ),
  tar_target(
    daily_amo,
    monthly_to_daily(amo_monthly,
                     series_config$date_range$start,
                     series_config$date_range$end)
  ),
  tar_target(
    cf_baseline_means,
    {
      bw <- parameters$baselines$primary
      list(
        GMST = mean(annual_gmst$value[annual_gmst$year >= bw[1] &
                                       annual_gmst$year <= bw[2]], na.rm = TRUE),
        AMO  = mean(annual_amo$value[annual_amo$year >= bw[1] &
                                      annual_amo$year <= bw[2]], na.rm = TRUE)
      )
    }
  ),
  tar_target(
    cf_gammas,
    {
      # Non-headline sensitivity: series-wide median gamma applied uniformly
      # across the year (the original, pre-review design). Kept only as a
      # comparison point for the season-specific headline below.
      g_gmst <- fp_dlm_seasonal_summary |> dplyr::filter(.data$driver == "GMST")
      g_amo  <- fp_dlm_seasonal_summary |> dplyr::filter(.data$driver == "AMO")
      list(
        GMST = stats::setNames(g_gmst$gamma_median_seasons, g_gmst$series_id),
        AMO  = stats::setNames(g_amo$gamma_median_seasons,  g_amo$series_id)
      )
    }
  ),
  # Season-specific gamma (reviewer Stage 2, Task 2.7 - new headline): apply
  # the (series x season x driver) DLM coefficient to the months of that
  # season, rather than a single series-wide median applied all year. For
  # sd24_bottom, GMST gamma spans ~3x across seasons (0.878-2.446) - a single
  # median obscures that the forcing is itself seasonal.
  tar_target(
    cf_gammas_seasonal,
    {
      by_driver <- function(drv) {
        sub <- fp_dlm_seasonal |> dplyr::filter(.data$driver == drv)
        stats::setNames(
          lapply(unique(sub$series_id), function(sid) {
            s <- sub |> dplyr::filter(.data$series_id == sid)
            stats::setNames(s$gamma, s$season)
          }),
          unique(sub$series_id)
        )
      }
      list(GMST = by_driver("GMST"), AMO = by_driver("AMO"))
    }
  ),
  # Detected-only variant (reviewer Stage 2, Task 2.7): zero out any
  # (series x season x driver) combination that was not statistically
  # detected (90% CI includes zero) rather than subtracting a gamma that
  # isn't distinguishable from zero - e.g. sd22_bottom AMO has
  # n_detected_seasons = 0 in the headline summary, yet a nonzero gamma was
  # still being subtracted from every day of every season for that series.
  tar_target(
    cf_gammas_seasonal_detected_only,
    {
      by_driver <- function(drv) {
        sub <- fp_dlm_seasonal |> dplyr::filter(.data$driver == drv)
        stats::setNames(
          lapply(unique(sub$series_id), function(sid) {
            s <- sub |> dplyr::filter(.data$series_id == sid)
            stats::setNames(ifelse(s$detected, s$gamma, 0), s$season)
          }),
          unique(sub$series_id)
        )
      }
      list(GMST = by_driver("GMST"), AMO = by_driver("AMO"))
    }
  ),
  tar_target(
    counterfactual_summary,
    {
      drivers <- list(GMST = daily_gmst, AMO = daily_amo)
      bw <- parameters$baselines$primary
      series_data <- list(
        sd22_surface = sd22_surface, sd22_bottom = sd22_bottom,
        sd24_surface = sd24_surface, sd24_bottom = sd24_bottom
      )
      out <- purrr::imap_dfr(series_data, function(obs, sid) {
        gammas <- list(
          GMST = cf_gammas_seasonal$GMST[[sid]],
          AMO  = cf_gammas_seasonal$AMO[[sid]]
        )
        cf <- build_counterfactual_seasonal(obs, drivers, gammas, cf_baseline_means)
        s <- summarise_counterfactual(cf, bw)
        s$series_id <- sid
        s
      })
      readr::write_csv(out, here::here("outputs", "tables", "counterfactual_summary.csv"))
      out
    }
  ),

  # Two counterfactual sensitivities (reviewer Stage 2, Task 2.7), compared
  # against the season-specific headline above: (i) the original series-wide
  # median-gamma design, and (ii) season-specific gamma but zeroing out
  # undetected (series x season x driver) combinations.
  tar_target(
    counterfactual_summary_median_gamma,
    {
      drivers <- list(GMST = daily_gmst, AMO = daily_amo)
      series_data <- list(
        sd22_surface = sd22_surface, sd22_bottom = sd22_bottom,
        sd24_surface = sd24_surface, sd24_bottom = sd24_bottom
      )
      out <- purrr::imap_dfr(series_data, function(obs, sid) {
        gammas <- list(GMST = cf_gammas$GMST[[sid]], AMO = cf_gammas$AMO[[sid]])
        cf <- build_counterfactual(obs, drivers, gammas, cf_baseline_means)
        s <- summarise_counterfactual(cf, parameters$baselines$primary)
        s$series_id <- sid
        s
      })
      readr::write_csv(out, here::here("outputs", "tables", "counterfactual_summary_median_gamma.csv"))
      out
    }
  ),
  tar_target(
    counterfactual_summary_detected_only,
    {
      drivers <- list(GMST = daily_gmst, AMO = daily_amo)
      series_data <- list(
        sd22_surface = sd22_surface, sd22_bottom = sd22_bottom,
        sd24_surface = sd24_surface, sd24_bottom = sd24_bottom
      )
      out <- purrr::imap_dfr(series_data, function(obs, sid) {
        gammas <- list(
          GMST = cf_gammas_seasonal_detected_only$GMST[[sid]],
          AMO  = cf_gammas_seasonal_detected_only$AMO[[sid]]
        )
        cf <- build_counterfactual_seasonal(obs, drivers, gammas, cf_baseline_means)
        s <- summarise_counterfactual(cf, parameters$baselines$primary)
        s$series_id <- sid
        s
      })
      readr::write_csv(out, here::here("outputs", "tables", "counterfactual_summary_detected_only.csv"))
      out
    }
  ),
  tar_target(
    counterfactual_comparison,
    {
      by_series <- function(df, label) {
        df |> dplyr::filter(.data$year >= 2010) |>
          dplyr::group_by(.data$series_id) |>
          dplyr::summarise(total_attributable = sum(.data$attributable_days, na.rm = TRUE), .groups = "drop") |>
          dplyr::mutate(variant = label)
      }
      out <- dplyr::bind_rows(
        by_series(counterfactual_summary, "seasonal_gamma_headline"),
        by_series(counterfactual_summary_median_gamma, "median_gamma_sensitivity"),
        by_series(counterfactual_summary_detected_only, "detected_only_sensitivity")
      ) |>
        tidyr::pivot_wider(names_from = "variant", values_from = "total_attributable")
      readr::write_csv(out, here::here("outputs", "tables", "counterfactual_comparison.csv"))
      out
    }
  ),

  # --- Numbers manifest (Phase 3) ----------------------------------------
  tar_target(
    numbers_phase3,
    {
      updates <- list()
      for (i in seq_len(nrow(fp_dlm))) {
        r <- fp_dlm[i, ]
        prefix <- sprintf("fp.dlm.%s.%s", r$series_id, tolower(r$driver))
        updates[[paste0(prefix, ".gamma")]] <- r$gamma
        updates[[paste0(prefix, ".ci_lower")]] <- r$ci_lower
        updates[[paste0(prefix, ".ci_upper")]] <- r$ci_upper
        updates[[paste0(prefix, ".detected")]] <- r$detected
      }
      # Annual DLM (sensitivity)
      for (drv in c("GMST", "NAO", "AMO")) {
        sub <- fp_dlm |> dplyr::filter(.data$driver == drv)
        updates[[sprintf("fp.dlm_annual.%s.range_min", tolower(drv))]] <- min(sub$gamma, na.rm = TRUE)
        updates[[sprintf("fp.dlm_annual.%s.range_max", tolower(drv))]] <- max(sub$gamma, na.rm = TRUE)
      }
      # Seasonal DLM (HEADLINE)
      for (drv in c("GMST", "NAO", "AMO")) {
        sub <- fp_dlm_seasonal |> dplyr::filter(.data$driver == drv, !is.na(.data$gamma))
        if (nrow(sub) == 0L) next
        for (i in seq_len(nrow(sub))) {
          r <- sub[i, ]
          prefix <- sprintf("fp.dlm_seasonal.%s.%s.%s",
                             r$series_id, tolower(r$season), tolower(r$driver))
          updates[[paste0(prefix, ".gamma")]] <- r$gamma
          updates[[paste0(prefix, ".best_lag")]] <- r$best_lag
          updates[[paste0(prefix, ".detected")]] <- r$detected
        }
        updates[[sprintf("fp.dlm_seasonal.%s.range_min", tolower(drv))]] <- min(sub$gamma, na.rm = TRUE)
        updates[[sprintf("fp.dlm_seasonal.%s.range_max", tolower(drv))]] <- max(sub$gamma, na.rm = TRUE)
        updates[[sprintf("fp.dlm_seasonal.%s.n_detected", tolower(drv))]] <- sum(sub$detected, na.rm = TRUE)
        updates[[sprintf("fp.dlm_seasonal.%s.n_total", tolower(drv))]] <- nrow(sub)
      }

      # Q/H ratio for the headline seasonal DLM (2.9)
      qh <- fp_dlm_seasonal$q_over_h[is.finite(fp_dlm_seasonal$q_over_h)]
      updates[["fp.dlm_seasonal.q_over_h.range_min"]] <- min(qh, na.rm = TRUE)
      updates[["fp.dlm_seasonal.q_over_h.range_max"]] <- max(qh, na.rm = TRUE)

      # Fixed-lag sensitivity (2.8): compare gamma and detection against the
      # lag-searched headline for the same (series x season x driver).
      fixed <- fp_dlm_seasonal_fixed_lag |>
        dplyr::select("series_id", "season", "driver", gamma_fixed = "gamma", detected_fixed = "detected")
      searched <- fp_dlm_seasonal |>
        dplyr::filter(.data$driver %in% c("NAO", "AMO")) |>
        dplyr::select("series_id", "season", "driver", gamma_searched = "gamma", detected_searched = "detected")
      lag_cmp <- dplyr::inner_join(fixed, searched, by = c("series_id", "season", "driver"))
      updates[["fp.dlm_fixed_lag.n_detected"]] <- sum(lag_cmp$detected_fixed, na.rm = TRUE)
      updates[["fp.dlm_fixed_lag.n_detected_searched"]] <- sum(lag_cmp$detected_searched, na.rm = TRUE)
      updates[["fp.dlm_fixed_lag.n_total"]] <- nrow(lag_cmp)
      gamma_ratio <- lag_cmp$gamma_fixed / lag_cmp$gamma_searched
      updates[["fp.dlm_fixed_lag.gamma_ratio.range_min"]] <- min(gamma_ratio, na.rm = TRUE)
      updates[["fp.dlm_fixed_lag.gamma_ratio.range_max"]] <- max(gamma_ratio, na.rm = TRUE)

      # DLM identifiability sensitivity (2.9): no-level vs. headline; fixed
      # Q/H grid range. Several (series x driver) combinations flip sign
      # between the headline and no-level fits (all four AMO series do), so
      # a ratio of the two is not a meaningful single number - report sign
      # flips and magnitude ranges separately instead.
      qr <- fp_dlm_qr_sensitivity$summary
      updates[["fp.dlm_qr.n_sign_flip_no_level"]] <-
        sum(sign(qr$gamma_headline) != sign(qr$gamma_no_level), na.rm = TRUE)
      updates[["fp.dlm_qr.n_total"]] <- nrow(qr)
      amo <- qr |> dplyr::filter(.data$driver == "AMO")
      updates[["fp.dlm_qr.amo_sign_flip.n"]] <-
        sum(sign(amo$gamma_headline) != sign(amo$gamma_no_level), na.rm = TRUE)
      updates[["fp.dlm_qr.amo_sign_flip.n_total"]] <- nrow(amo)

      grid <- fp_dlm_qr_sensitivity$grid
      grid_range_by_combo <- grid |> dplyr::group_by(.data$series_id, .data$driver) |>
        dplyr::summarise(range = max(.data$gamma_fixed_qr, na.rm = TRUE) - min(.data$gamma_fixed_qr, na.rm = TRUE),
                         .groups = "drop")
      updates[["fp.dlm_qr.grid_range_within_combo.range_min"]] <- min(grid_range_by_combo$range, na.rm = TRUE)
      updates[["fp.dlm_qr.grid_range_within_combo.range_max"]] <- max(grid_range_by_combo$range, na.rm = TRUE)
      worst <- grid_range_by_combo |> dplyr::arrange(dplyr::desc(.data$range)) |> dplyr::slice(1)
      updates[["fp.dlm_qr.grid_range_within_combo.worst_series"]] <- worst$series_id
      updates[["fp.dlm_qr.grid_range_within_combo.worst_driver"]] <- worst$driver

      cf <- counterfactual_summary
      post <- cf |> dplyr::filter(.data$year >= 2010)
      per_series <- post |> dplyr::group_by(.data$series_id) |>
        dplyr::summarise(total_attributable = sum(.data$attributable_days, na.rm = TRUE),
                         .groups = "drop")
      for (i in seq_len(nrow(per_series))) {
        updates[[sprintf("counterfactual.attributable_mhw_days_post2010.%s",
                         per_series$series_id[i])]] <- per_series$total_attributable[i]
      }
      updates[["counterfactual.attributable_mhw_days_post2010.range_min"]] <-
        min(per_series$total_attributable, na.rm = TRUE)
      updates[["counterfactual.attributable_mhw_days_post2010.range_max"]] <-
        max(per_series$total_attributable, na.rm = TRUE)

      # Season-specific vs. median-gamma vs. detected-only comparison (2.7)
      comp <- counterfactual_comparison
      diff_vs_median <- abs(100 * (comp$seasonal_gamma_headline / comp$median_gamma_sensitivity - 1))
      updates[["counterfactual.seasonal_vs_median.pct_diff.range_min"]] <- min(diff_vs_median, na.rm = TRUE)
      updates[["counterfactual.seasonal_vs_median.pct_diff.range_max"]] <- max(diff_vs_median, na.rm = TRUE)
      diff_vs_detected <- abs(100 * (comp$detected_only_sensitivity / comp$seasonal_gamma_headline - 1))
      updates[["counterfactual.seasonal_vs_detected_only.pct_diff.range_min"]] <- min(diff_vs_detected, na.rm = TRUE)
      updates[["counterfactual.seasonal_vs_detected_only.pct_diff.range_max"]] <- max(diff_vs_detected, na.rm = TRUE)

      update_numbers(updates)
    },
    format = "file"
  ),

  # --- Probabilistic attribution -----------------------------------------
  tar_target(series_data_list,
             list(sd22_surface = sd22_surface, sd22_bottom = sd22_bottom,
                  sd24_surface = sd24_surface, sd24_bottom = sd24_bottom)),
  tar_target(
    probabilistic_attribution,
    run_probabilistic_all(series_data_list,
                          ref_period = parameters$probabilistic$ref_period,
                          current_period = parameters$probabilistic$current_period,
                          threshold_pct = parameters$mhw$threshold_pct,
                          n_boot = parameters$probabilistic$bootstrap_n)
  ),
  tar_target(
    probabilistic_csv,
    write_probabilistic(probabilistic_attribution,
                        here::here("outputs", "tables", "probabilistic_attribution.csv")),
    format = "file"
  ),

  # --- MHW detection (Hobday) --------------------------------------------
  tar_target(
    mhw_events_list,
    purrr::map(series_data_list, function(df) {
      detect_mhw_events(df,
                        climatology_period = parameters$mhw$reference_period,
                        threshold_pct = parameters$mhw$threshold_pct,
                        min_duration_days = parameters$mhw$min_duration_days,
                        climatology_window_days = parameters$mhw$climatology_window_days)
    })
  ),
  tar_target(
    mhw_events_csv,
    write_mhw_events(mhw_events_list,
                      here::here("outputs", "tables", "mhw_events.csv")),
    format = "file"
  ),

  # --- MHW attribution pre/post-ToE --------------------------------------
  tar_target(
    mhw_attribution,
    run_mhw_attribution_all(mhw_events_list, toe_primary)
  ),
  tar_target(
    mhw_attribution_csv,
    {
      readr::write_csv(mhw_attribution, here::here("outputs", "tables", "mhw_pre_post_toe.csv"))
      here::here("outputs", "tables", "mhw_pre_post_toe.csv")
    },
    format = "file"
  ),

  # --- EVA + record-shattering -------------------------------------------
  tar_target(
    eva_result,
    run_eva_all(series_data_list,
                baseline_period = parameters$baselines$primary,
                return_periods = parameters$eva$return_periods,
                rs_classification = parameters$eva$classification,
                rs_return_period = parameters$eva$rs_return_period,
                rs_tail = parameters$eva$rs_tail,
                rs_classify_bound = parameters$eva$rs_classify_bound)
  ),
  tar_target(
    eva_csvs,
    write_eva_outputs(eva_result,
                      list(return_levels = here::here("outputs", "tables", "eva_return_levels.csv"),
                           nonstationary = here::here("outputs", "tables", "eva_nonstationary.csv"),
                           classification = here::here("outputs", "tables", "record_shattering_classification.csv"),
                           classification_alt = here::here("outputs", "tables", "record_shattering_classification_sensitivity.csv"),
                           classification_alt_events = here::here("outputs", "tables", "record_shattering_sensitivity_events.csv"),
                           shape_summary = here::here("outputs", "tables", "eva_shape_summary.csv"),
                           pooled_shape = here::here("outputs", "tables", "eva_pooled_shape.csv"),
                           plotting_positions = here::here("outputs", "tables", "eva_plotting_positions.csv")))
  ),

  # --- Numbers manifest (Phase 4) ----------------------------------------
  tar_target(
    numbers_phase4,
    {
      updates <- list()
      for (i in seq_len(nrow(probabilistic_attribution))) {
        r <- probabilistic_attribution[i, ]
        prefix <- sprintf("probabilistic.%s", r$series_id)
        updates[[paste0(prefix, ".pr")]] <- r$pr
        updates[[paste0(prefix, ".far")]] <- r$far
        updates[[paste0(prefix, ".pr_ci_lower")]] <- r$pr_ci_lower
        updates[[paste0(prefix, ".pr_ci_upper")]] <- r$pr_ci_upper
        updates[[paste0(prefix, ".ks_p")]] <- r$ks_pvalue
        updates[[paste0(prefix, ".block_length_ref")]] <- r$block_length_ref
        updates[[paste0(prefix, ".block_length_cur")]] <- r$block_length_cur
      }
      updates[["probabilistic.pr.range_min"]] <- min(probabilistic_attribution$pr, na.rm = TRUE)
      updates[["probabilistic.pr.range_max"]] <- max(probabilistic_attribution$pr, na.rm = TRUE)
      updates[["probabilistic.far.range_min"]] <- min(probabilistic_attribution$far, na.rm = TRUE)
      updates[["probabilistic.far.range_max"]] <- max(probabilistic_attribution$far, na.rm = TRUE)
      updates[["probabilistic.pr_ci_lower.range_min"]] <- min(probabilistic_attribution$pr_ci_lower, na.rm = TRUE)
      updates[["probabilistic.pr_ci_upper.range_max"]] <- max(probabilistic_attribution$pr_ci_upper, na.rm = TRUE)
      updates[["probabilistic.block_length.range_min"]] <-
        min(c(probabilistic_attribution$block_length_ref, probabilistic_attribution$block_length_cur), na.rm = TRUE)
      updates[["probabilistic.block_length.range_max"]] <-
        max(c(probabilistic_attribution$block_length_ref, probabilistic_attribution$block_length_cur), na.rm = TRUE)
      for (i in seq_len(nrow(mhw_attribution))) {
        r <- mhw_attribution[i, ]
        prefix <- sprintf("mhw.%s", r$series_id)
        updates[[paste0(prefix, ".risk_ratio")]] <- r$risk_ratio
        updates[[paste0(prefix, ".far")]] <- r$far
        updates[[paste0(prefix, ".duration_change_pct")]] <- r$duration_change_pct
      }
      updates[["mhw.risk_ratio.range_min"]] <- min(mhw_attribution$risk_ratio, na.rm = TRUE)
      updates[["mhw.risk_ratio.range_max"]] <- max(mhw_attribution$risk_ratio, na.rm = TRUE)
      updates[["mhw.duration_change_pct.range_min"]] <- min(mhw_attribution$duration_change_pct, na.rm = TRUE)
      updates[["mhw.duration_change_pct.range_max"]] <- max(mhw_attribution$duration_change_pct, na.rm = TRUE)
      updates[["mhw.median_duration_change_pct.range_min"]] <- min(mhw_attribution$median_duration_change_pct, na.rm = TRUE)
      updates[["mhw.median_duration_change_pct.range_max"]] <- max(mhw_attribution$median_duration_change_pct, na.rm = TRUE)
      n_shatter <- eva_result$classification |>
        dplyr::filter(.data$is_shattering) |>
        dplyr::group_by(.data$series_id, .data$season) |>
        dplyr::summarise(n = dplyr::n(), .groups = "drop")
      for (i in seq_len(nrow(n_shatter))) {
        updates[[sprintf("eva.record_shattering.%s.%s.n",
                          n_shatter$series_id[i], tolower(n_shatter$season[i]))]] <- n_shatter$n[i]
      }
      updates[["eva.record_shattering.total"]] <- sum(eva_result$classification$is_shattering)
      updates[["eva.record_shattering.post2010"]] <-
        sum(eva_result$classification$is_shattering & eva_result$classification$season_year >= 2010)
      updates[["eva.record_shattering.gev_mode"]] <- unique(eva_result$classification$gev_mode)[1]
      if (!is.null(eva_result$classification_alt) && nrow(eva_result$classification_alt) > 0L) {
        updates[["eva.record_shattering.alt.total"]] <- sum(eva_result$classification_alt$is_shattering)
        updates[["eva.record_shattering.alt.gev_mode"]] <- unique(eva_result$classification_alt$gev_mode)[1]
      }

      # --- GEV shape stability + AIC/LRT (reviewer Stage 2, 2.3 & 2.4) ------
      updates[["eva.shape.range_min"]] <- min(eva_result$shape_summary$shape, na.rm = TRUE)
      updates[["eva.shape.range_max"]] <- max(eva_result$shape_summary$shape, na.rm = TRUE)
      updates[["eva.shape.n_negative"]] <- sum(eva_result$shape_summary$shape < 0, na.rm = TRUE)
      updates[["eva.shape.n_positive"]] <- sum(eva_result$shape_summary$shape > 0, na.rm = TRUE)
      updates[["eva.shape.ci_method_used"]] <- paste(sort(unique(na.omit(eva_result$shape_summary$shape_ci_method))), collapse = ", ")

      updates[["eva.pooled_shape.range_min"]] <- min(eva_result$pooled_shape$pooled_shape, na.rm = TRUE)
      updates[["eva.pooled_shape.range_max"]] <- max(eva_result$pooled_shape$pooled_shape, na.rm = TRUE)

      # Recount record-shattering exceedances against the point estimate vs.
      # the (now correctly computed) upper-CI bound - the reviewer's explicit
      # ask: "if the count survives [under the upper bound], the finding is
      # much strengthened; if not, it is largely an extrapolation artefact."
      updates[["eva.record_shattering.vs_point_estimate.total"]] <-
        sum(eva_result$classification$annual_max_anom > eva_result$classification$rl_rs_point_estimate,
            na.rm = TRUE)
      updates[["eva.record_shattering.ci_method_used"]] <-
        paste(sort(unique(na.omit(eva_result$classification$rl_rs_ci_method))), collapse = ", ")

      n_extrap <- eva_result$return_levels |> dplyr::filter(.data$extrapolated)
      updates[["eva.return_levels.n_extrapolated_beyond_n"]] <- nrow(n_extrap)
      updates[["eva.return_levels.n_maxima_min"]] <- min(eva_result$return_levels |>
        dplyr::distinct(.data$series_id, .data$season, .data$return_period) |> nrow(), na.rm = TRUE)

      n_ns_better_aic <- sum(eva_result$nonstationary$aic_ns < eva_result$nonstationary$aic_stationary, na.rm = TRUE)
      n_ns_sig <- sum(eva_result$nonstationary$p_lrt < 0.05, na.rm = TRUE)
      updates[["eva.nonstationary.n_better_aic"]] <- n_ns_better_aic
      # LRT-significant but AIC prefers stationary: only possible for 0 < D < 2
      updates[["eva.nonstationary.n_lrt_aic_conflict"]] <-
        sum(eva_result$nonstationary$p_lrt < 0.05 &
            eva_result$nonstationary$aic_ns > eva_result$nonstationary$aic_stationary, na.rm = TRUE)
      updates[["eva.nonstationary.n_significant_lrt"]] <- n_ns_sig
      updates[["eva.nonstationary.n_total"]] <- nrow(eva_result$nonstationary)
      updates[["eva.nonstationary.aic_gap.range_min"]] <-
        min(eva_result$nonstationary$aic_ns - eva_result$nonstationary$aic_stationary, na.rm = TRUE)
      updates[["eva.nonstationary.aic_gap.range_max"]] <-
        max(eva_result$nonstationary$aic_ns - eva_result$nonstationary$aic_stationary, na.rm = TRUE)
      updates[["eva.nonstationary.n_nonconverged"]] <-
        sum(eva_result$nonstationary$convergence_stationary != 0 |
            eva_result$nonstationary$convergence_ns != 0, na.rm = TRUE)
      updates[["eva.nonstationary.n_restarts_improved_any"]] <-
        sum(eva_result$nonstationary$n_restarts_improved > 0, na.rm = TRUE)

      update_numbers(updates)
    },
    format = "file"
  ),

  # --- Fingerprinting report ---------------------------------------------
  tar_target(
    fingerprinting_report,
    {
      source(here::here("R", "render_fingerprinting_report.R"))
      render_fingerprinting_report(
        fp_dlm_seasonal, fp_dlm_seasonal_summary,
        fp_dlm, fp_tls, fp_of, counterfactual_summary,
        here::here("outputs", "reports", "fingerprinting_report.md")
      )
    },
    format = "file"
  ),

  # --- Reports for changepoint + ToE -------------------------------------
  tar_target(
    changepoint_report,
    {
      source(here::here("R", "render_changepoint_report.R"))
      render_changepoint_report(
        changepoint_all, changepoint_consensus_table,
        here::here("outputs", "reports", "changepoint_report.md")
      )
    },
    format = "file"
  ),
  tar_target(
    toe_report,
    {
      source(here::here("R", "render_toe_report.R"))
      render_toe_report(
        toe_primary, toe_recent, toe_wmo,
        toe_conservative, toe_length_sensitivity, toe_musigma_sensitivity,
        here::here("outputs", "reports", "toe_report.md")
      )
    },
    format = "file"
  ),

  # --- Event Attribution -------------------------------------------------
  tar_target(
    event_attribution,
    run_event_attribution_all(
      mhw_events_list,
      gam_k = parameters$event_attribution$gam_k,
      gam_method = parameters$event_attribution$gam_method,
      e2_threshold_main = parameters$event_attribution$e2_threshold_main,
      e2_threshold_grid = parameters$event_attribution$e2_threshold_grid,
      n_boot = parameters$event_attribution$bootstrap_n,
      factual_period = parameters$event_attribution$factual_period,
      early_period = parameters$event_attribution$early_period
    )
  ),
  tar_target(
    event_attribution_main_csv,
    {
      readr::write_csv(event_attribution$main,
                        here::here("outputs", "tables", "event_attribution_main.csv"))
      here::here("outputs", "tables", "event_attribution_main.csv")
    },
    format = "file"
  ),
  tar_target(
    event_attribution_grid_csv,
    {
      readr::write_csv(event_attribution$grid,
                        here::here("outputs", "tables", "event_attribution_grid.csv"))
      here::here("outputs", "tables", "event_attribution_grid.csv")
    },
    format = "file"
  ),
  tar_target(
    event_attribution_deforced_csv,
    {
      readr::write_csv(event_attribution$deforced,
                        here::here("outputs", "tables", "event_attribution_deforced.csv"))
      here::here("outputs", "tables", "event_attribution_deforced.csv")
    },
    format = "file"
  ),

  # GAM endpoint-flexibility sensitivity (reviewer Stage 2, Task 2.5 - "the
  # most important robustness check in the paper"): recompute the main-
  # threshold PR under lower-k GAMs and non-GAM (linear/monotone) trend specs.
  tar_target(
    event_attribution_gam_sensitivity,
    run_gam_sensitivity_all(
      mhw_events_list,
      e2_threshold_main = parameters$event_attribution$e2_threshold_main,
      factual_period = parameters$event_attribution$factual_period,
      early_period = parameters$event_attribution$early_period,
      k_grid = c(4, 6, 8),
      n_boot = parameters$event_attribution$bootstrap_n
    )
  ),
  tar_target(
    event_attribution_gam_sensitivity_csv,
    {
      readr::write_csv(event_attribution_gam_sensitivity,
                       here::here("outputs", "tables", "event_attribution_gam_sensitivity.csv"))
      here::here("outputs", "tables", "event_attribution_gam_sensitivity.csv")
    },
    format = "file"
  ),

  # --- Numbers manifest (Phase 5) ----------------------------------------
  tar_target(
    numbers_phase5,
    {
      updates <- list()
      for (i in seq_len(nrow(event_attribution$main))) {
        r <- event_attribution$main[i, ]
        prefix <- sprintf("event_attribution.%s.e2_%d", r$series_id, r$threshold)
        updates[[paste0(prefix, ".pr")]] <- r$pr
        updates[[paste0(prefix, ".far")]] <- r$far
        updates[[paste0(prefix, ".pr_ci_lower")]] <- r$pr_ci_lower
        updates[[paste0(prefix, ".pr_ci_upper")]] <- r$pr_ci_upper
        updates[[paste0(prefix, ".far_ci_lower")]] <- r$far_ci_lower
        updates[[paste0(prefix, ".far_ci_upper")]] <- r$far_ci_upper
      }
      hl <- event_attribution$main |>
        dplyr::filter(.data$series_id == "sd22_bottom",
                      .data$threshold == 150)
      if (nrow(hl) > 0L) {
        updates[["event_attribution.headline.pr"]] <- hl$pr
        updates[["event_attribution.headline.far"]] <- hl$far
        updates[["event_attribution.headline.gam_edf"]] <- hl$gam_edf
      }

      # GAM endpoint-flexibility sensitivity (2.5)
      gs_bottom <- event_attribution_gam_sensitivity |>
        dplyr::filter(.data$series_id == "sd22_bottom")
      for (i in seq_len(nrow(gs_bottom))) {
        r <- gs_bottom[i, ]
        updates[[sprintf("event_attribution.gam_sensitivity.sd22_bottom.%s.pr", r$method)]] <- r$pr
        updates[[sprintf("event_attribution.gam_sensitivity.sd22_bottom.%s.edf", r$method)]] <- r$edf
      }
      updates[["event_attribution.gam_sensitivity.sd22_bottom.pr_range_min"]] <-
        min(gs_bottom$pr, na.rm = TRUE)
      updates[["event_attribution.gam_sensitivity.sd22_bottom.pr_range_max"]] <-
        max(gs_bottom$pr, na.rm = TRUE)

      update_numbers(updates)
    },
    format = "file"
  ),

  # --- Event attribution report ------------------------------------------
  tar_target(event_attribution_report, {
    source(here::here("R", "render_event_attribution_report.R"))
    render_event_attribution_report(event_attribution,
                                     here::here("outputs", "reports", "event_attribution_report.md"))
  }, format = "file"),

  # --- Phase 4 reports ---------------------------------------------------
  tar_target(probabilistic_report, {
    source(here::here("R", "render_probabilistic_report.R"))
    render_probabilistic_report(probabilistic_attribution,
                                 here::here("outputs", "reports", "probabilistic_report.md"))
  }, format = "file"),
  tar_target(mhw_attribution_report, {
    source(here::here("R", "render_mhw_attribution_report.R"))
    render_mhw_attribution_report(mhw_attribution,
                                   here::here("outputs", "reports", "mhw_attribution_report.md"))
  }, format = "file"),
  tar_target(eva_report, {
    source(here::here("R", "render_eva_report.R"))
    render_eva_report(eva_result,
                       here::here("outputs", "reports", "eva_report.md"))
  }, format = "file"),

  # --- Manuscript draft (numbers auto-injected) --------------------------
  tar_target(
    manuscript_template_file,
    here::here("manuscript", "draft_template.md"),
    format = "file"
  ),
  tar_target(
    manuscript_draft,
    {
      # Force numbers manifest dependency by referencing the targets
      # that write into outputs/numbers.json
      .deps <- list(numbers_phase2, numbers_phase3, numbers_phase4, numbers_phase5,
                    toe_table1_csv)
      inject_numbers(
        template_path = manuscript_template_file,
        numbers_path  = here::here("outputs", "numbers.json"),
        out_path      = here::here("manuscript", "draft.md")
      )
    },
    format = "file"
  ),

  # --- Publication figures -----------------------------------------------
  tar_target(
    figure_01,
    {
      # build_fig_01() reads its inputs by path rather than as target args;
      # force the dependency explicitly so it rebuilds when any of these change.
      .deps <- list(toe_primary_csv, toe_recent_csv, toe_wmo_csv, toe_endyear_sweep_csv,
                    seasonal_means_csv)
      build_fig_01()
    }
  ),
  # build_fig_0X() functions all read their inputs by path rather than as
  # target args (same latent gap fixed for figure_01 in Stage 1 of the
  # review) - force the dependency explicitly so each rebuilds when its
  # inputs change, rather than silently going stale. This is exactly the
  # failure mode Stage 0 diagnosed for the submission package: numbers can
  # change while a "current" figure keeps showing an old result.
  tar_target(
    figure_02,
    {
      .deps <- list(fp_dlm_seasonal_csv, fingerprinting_csvs, counterfactual_summary)
      build_fig_02()
    }
  ),
  tar_target(
    figure_03,
    {
      .deps <- list(probabilistic_csv, mhw_attribution_csv, mhw_events_csv, eva_csvs)
      build_fig_03()
    }
  ),
  tar_target(
    figure_04,
    {
      .deps <- list(event_attribution_deforced_csv, event_attribution_grid_csv, event_attribution_main_csv)
      build_fig_04()
    }
  ),
  tar_target(
    figure_05,
    {
      .deps <- list(eva_csvs)
      build_fig_05()
    }
  ),

  # --- Session info (regenerated every run) ------------------------------
  tar_target(
    session_info,
    {
      source(here::here("R", "snapshot_session.R"))
      snapshot_session_info(here::here("outputs", "sessionInfo.txt"))
    },
    format = "file",
    cue = tar_cue(mode = "always")
  )
)
