library(tidyverse)
library(here)

render_toe_report <- function(toe_primary, toe_conservative, toe_wmo, out_path) {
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
    dplyr::left_join(toe_conservative |> dplyr::select(.data$series_id, .data$season,
                                                       conservative = .data$toe_year),
                     by = c("series_id", "season")) |>
    dplyr::left_join(toe_wmo |> dplyr::select(.data$series_id, .data$season,
                                              wmo = .data$toe_year),
                     by = c("series_id", "season"))

  med_shift_cons <- median(combos$conservative - combos$primary, na.rm = TRUE)
  med_shift_wmo  <- median(combos$wmo - combos$primary, na.rm = TRUE)

  lines <- c(lines,
             sprintf("- Conservative (1950–1980): median shift = %+.1f years", med_shift_cons),
             sprintf("- WMO standard (1961–1990): median shift = %+.1f years", med_shift_wmo),
             "",
             "## 3. Headline counts",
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
