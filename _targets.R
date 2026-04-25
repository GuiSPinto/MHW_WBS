library(targets)
library(tarchetypes)

tar_option_set(
  packages = c("tidyverse", "lubridate", "yaml", "here",
               "changepoint", "strucchange", "boot", "jsonlite"),
  format = "rds"
)

source("R/00_data_prep.R")
source("R/data_qc.R")
source("R/seasonal_means.R")
source("R/06_changepoint.R")
source("R/01_toe.R")
source("R/numbers_io.R")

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
