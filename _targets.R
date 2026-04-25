library(targets)
library(tarchetypes)

tar_option_set(
  packages = c("tidyverse", "lubridate", "yaml", "here",
               "changepoint", "strucchange", "boot", "jsonlite", "KFAS"),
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

# --- Sources --------------------------------------------------------------
# Authoritative source paths (identified during Task 7 audit).
SRC_TEMP <- "/Users/christianmollmann/Documents/Papers/Gui/final_analyses/consolidated_optimal_fingerprinting_temperature/mhw_temp_climate_att_analysis_daily.csv"
SRC_DRIVERS <- "/Users/christianmollmann/Documents/Papers/Gui/final_analyses/consolidated_optimal_fingerprinting_temperature/ClimateDrivers_GMST_AMO_NAO_1950_2024_long_CLEAN.csv"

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
    toe_conservative,
    run_toe_all(seasonal_means_table,
                parameters$baselines$conservative,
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
    toe_conservative_csv,
    write_toe_results(toe_conservative, here::here("outputs", "tables", "toe_results_conservative.csv")),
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
      # HEADLINE: counterfactual uses seasonal-DLM median γ per (series × driver)
      g_gmst <- fp_dlm_seasonal_summary |> dplyr::filter(.data$driver == "GMST")
      g_amo  <- fp_dlm_seasonal_summary |> dplyr::filter(.data$driver == "AMO")
      list(
        GMST = stats::setNames(g_gmst$gamma_median_seasons, g_gmst$series_id),
        AMO  = stats::setNames(g_amo$gamma_median_seasons,  g_amo$series_id)
      )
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
          GMST = cf_gammas$GMST[[sid]],
          AMO  = cf_gammas$AMO[[sid]]
        )
        cf <- build_counterfactual(obs, drivers, gammas, cf_baseline_means)
        s <- summarise_counterfactual(cf, bw)
        s$series_id <- sid
        s
      })
      readr::write_csv(out, here::here("outputs", "tables", "counterfactual_summary.csv"))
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
        toe_primary, toe_conservative, toe_wmo,
        here::here("outputs", "reports", "toe_report.md")
      )
    },
    format = "file"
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
