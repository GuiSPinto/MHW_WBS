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
                           classification_alt_events = here::here("outputs", "tables", "record_shattering_sensitivity_events.csv")))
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
      }
      updates[["probabilistic.pr.range_min"]] <- min(probabilistic_attribution$pr, na.rm = TRUE)
      updates[["probabilistic.pr.range_max"]] <- max(probabilistic_attribution$pr, na.rm = TRUE)
      updates[["probabilistic.far.range_min"]] <- min(probabilistic_attribution$far, na.rm = TRUE)
      updates[["probabilistic.far.range_max"]] <- max(probabilistic_attribution$far, na.rm = TRUE)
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
      n_shatter <- eva_result$classification |>
        dplyr::filter(.data$is_shattering) |>
        dplyr::group_by(.data$series_id, .data$season) |>
        dplyr::summarise(n = dplyr::n(), .groups = "drop")
      for (i in seq_len(nrow(n_shatter))) {
        updates[[sprintf("eva.record_shattering.%s.%s.n",
                          n_shatter$series_id[i], tolower(n_shatter$season[i]))]] <- n_shatter$n[i]
      }
      updates[["eva.record_shattering.total"]] <- sum(eva_result$classification$is_shattering)
      updates[["eva.record_shattering.gev_mode"]] <- unique(eva_result$classification$gev_mode)[1]
      if (!is.null(eva_result$classification_alt) && nrow(eva_result$classification_alt) > 0L) {
        updates[["eva.record_shattering.alt.total"]] <- sum(eva_result$classification_alt$is_shattering)
        updates[["eva.record_shattering.alt.gev_mode"]] <- unique(eva_result$classification_alt$gev_mode)[1]
      }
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
      }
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
      .deps <- list(numbers_phase2, numbers_phase3, numbers_phase4, numbers_phase5)
      inject_numbers(
        template_path = manuscript_template_file,
        numbers_path  = here::here("outputs", "numbers.json"),
        out_path      = here::here("manuscript", "draft.md")
      )
    },
    format = "file"
  ),

  # --- Publication figures -----------------------------------------------
  tar_target(figure_01, build_fig_01()),
  tar_target(figure_02, build_fig_02()),
  tar_target(figure_03, build_fig_03()),
  tar_target(figure_04, build_fig_04()),
  tar_target(figure_05, build_fig_05()),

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
