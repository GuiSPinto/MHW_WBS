library(tidyverse)
library(here)

render_toe_report <- function(toe_primary, toe_recent, toe_wmo,
                              toe_conservative = NULL, toe_length_sensitivity = NULL,
                              toe_musigma_sensitivity = NULL, out_path) {
  lines <- c(
    "# Time of Emergence Report",
    "",
    sprintf("**Generated:** %s", format(Sys.time(), "%Y-%m-%d %H:%M:%S %Z")),
    "",
    "## 1. Primary baseline (1950–1985)",
    "",
    "| Series | Season | ToE year | 90% CI | SNR (2015–2024) |",
    "|---|---|---|---|---|"
  )
  for (i in seq_len(nrow(toe_primary))) {
    r <- toe_primary[i, ]
    toe_str <- if (is.na(r$toe_year)) "_not emerged_" else as.character(r$toe_year)
    ci_str <- if (is.na(r$ci_lower)) "—" else sprintf("[%d, %d]",
                                                       as.integer(r$ci_lower),
                                                       as.integer(r$ci_upper))
    lines <- c(lines, sprintf("| %s | %s | %s | %s | %.2f |",
                              r$series_id, r$season, toe_str, ci_str, r$snr))
  }

  lines <- c(lines, "",
             "## 2. Baseline sensitivity",
             "",
             "Median ToE shift (years) when changing baseline:",
             "")

  combos <- toe_primary |>
    dplyr::select(.data$series_id, .data$season, primary = .data$toe_year) |>
    dplyr::left_join(toe_recent |> dplyr::select(.data$series_id, .data$season,
                                                 recent = .data$toe_year),
                     by = c("series_id", "season")) |>
    dplyr::left_join(toe_wmo |> dplyr::select(.data$series_id, .data$season,
                                              wmo = .data$toe_year),
                     by = c("series_id", "season"))

  med_shift_rec  <- median(combos$recent - combos$primary, na.rm = TRUE)
  med_shift_wmo  <- median(combos$wmo - combos$primary, na.rm = TRUE)

  lines <- c(lines,
             sprintf("- Recent (1986–2010, NOT a valid ToE reference - see below): median shift = %+.1f years", med_shift_rec),
             sprintf("- WMO standard (1961–1990): median shift = %+.1f years", med_shift_wmo))

  if (!is.null(toe_conservative)) {
    shift_cons <- combos |>
      dplyr::left_join(toe_conservative |> dplyr::select(.data$series_id, .data$season,
                                                          conservative = .data$toe_year),
                       by = c("series_id", "season"))
    med_shift_cons <- median(shift_cons$conservative - shift_cons$primary, na.rm = TRUE)
    lines <- c(lines,
               sprintf("- Conservative (1950–1980, restored): median shift = %+.1f years", med_shift_cons))
  }

  lines <- c(lines, "",
             "## 3. Why 1986-2010 is not used as a ToE reference",
             "",
             "It postdates the 1988 Great Baltic Regime Shift and contains several of the ToE",
             "dates it would otherwise be used to detect (e.g. SD22 surface MAM 2005, SD22 bottom",
             "DJF 2006 both fall inside it). It is retained only for the MHW detection climatology",
             "and the shifting-baseline diagnostic (`outputs/tables/shifting_baseline_diagnostic.csv`).")

  if (!is.null(toe_musigma_sensitivity)) {
    sigma_ratio <- toe_musigma_sensitivity$baseline_sd / toe_primary$baseline_sd
    n_changed <- sum(toe_musigma_sensitivity$toe_year != toe_primary$toe_year, na.rm = TRUE)
    lines <- c(lines, "",
               "## 4. Mu/sigma decoupling (mu: primary 1950-1985; sigma: recent 1986-2010)",
               "",
               sprintf("- Sigma ratio (recent / primary): %.2f – %.2f",
                       min(sigma_ratio, na.rm = TRUE), max(sigma_ratio, na.rm = TRUE)),
               sprintf("- Series-season combinations whose ToE year changed: %d / %d",
                       n_changed, nrow(toe_primary)),
               sprintf("- Emerged under this variant: %d / %d",
                       sum(!is.na(toe_musigma_sensitivity$toe_year)), nrow(toe_musigma_sensitivity)))
  }

  if (!is.null(toe_length_sensitivity)) {
    by_len <- toe_length_sensitivity |>
      dplyr::group_by(.data$baseline_length_years) |>
      dplyr::summarise(n_emerged = sum(!is.na(.data$toe_year)), n = dplyr::n(),
                       sd_range_lo = min(.data$baseline_sd, na.rm = TRUE),
                       sd_range_hi = max(.data$baseline_sd, na.rm = TRUE), .groups = "drop") |>
      dplyr::arrange(dplyr::desc(.data$baseline_length_years))
    lines <- c(lines, "",
               "## 5. Baseline-length sensitivity (end year fixed at 1985)",
               "",
               "| Length (yr) | Emerged | Sigma range |",
               "|---|---|---|")
    for (i in seq_len(nrow(by_len))) {
      r <- by_len[i, ]
      lines <- c(lines, sprintf("| %d | %d / %d | %.2f – %.2f |",
                                r$baseline_length_years, r$n_emerged, r$n,
                                r$sd_range_lo, r$sd_range_hi))
    }
  }

  lines <- c(lines, "",
             "## 6. Headline counts",
             "",
             sprintf("- Series-season combinations emerged (primary): %d / %d",
                     sum(!is.na(toe_primary$toe_year)), nrow(toe_primary)),
             sprintf("- ToE year range (primary): %d – %d",
                     min(toe_primary$toe_year, na.rm = TRUE),
                     max(toe_primary$toe_year, na.rm = TRUE)),
             sprintf("- SNR range (primary): %.2f – %.2f",
                     min(toe_primary$snr, na.rm = TRUE),
                     max(toe_primary$snr, na.rm = TRUE)))

  dir.create(dirname(out_path), recursive = TRUE, showWarnings = FALSE)
  writeLines(lines, out_path)
  out_path
}
