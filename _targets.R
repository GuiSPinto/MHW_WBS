library(targets)
library(tarchetypes)

tar_option_set(
  packages = c("tidyverse", "lubridate", "yaml", "here"),
  format = "rds"
)

source("R/00_data_prep.R")
source("R/data_qc.R")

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
