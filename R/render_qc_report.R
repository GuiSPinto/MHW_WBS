library(tidyverse)
library(here)

#' Render the QC report from the targets-built qc_summary and provenance inventory.
render_qc_report <- function(qc_summary, provenance_path, out_path) {
  prov <- readr::read_csv(provenance_path, show_col_types = FALSE)

  lines <- c(
    "# Data QC Report",
    "",
    sprintf("**Generated:** %s", format(Sys.time(), "%Y-%m-%d %H:%M:%S %Z")),
    "",
    "## 1. Canonical data sources",
    "",
    "Authoritative source files identified during the Phase 1 audit:",
    ""
  )

  if ("canonical_role" %in% names(prov)) {
    auth <- prov %>% dplyr::filter(!is.na(.data$canonical_role),
                                   .data$canonical_role != "ignore",
                                   .data$canonical_role != "derived")
    if (nrow(auth) > 0L) {
      lines <- c(lines,
        "| Canonical role | Source file | Folder |",
        "|---|---|---|",
        paste0("| ", auth$canonical_role, " | ", auth$file, " | ", auth$folder, " |")
      )
    } else {
      lines <- c(lines, "_(no canonical_role values yet annotated in `outputs/tables/data_provenance.csv`)_")
    }
  } else {
    lines <- c(lines, "_(annotate `canonical_role` in `outputs/tables/data_provenance.csv` and re-run report)_")
  }

  lines <- c(lines, "", "## 2. QC checks per series", "")

  by_series <- split(qc_summary, qc_summary$series)
  for (series_name in names(by_series)) {
    s <- by_series[[series_name]]
    overall <- if (all(s$passed)) "PASS" else "FAIL"
    lines <- c(lines,
      sprintf("### %s — %s", series_name, overall),
      "",
      "| Check | Passed | Value | Threshold | Message |",
      "|---|---|---|---|---|",
      paste0("| ", s$check, " | ", ifelse(s$passed, "yes", "**no**"),
             " | ", s$value, " | ", s$threshold, " | ", s$message, " |"),
      ""
    )
  }

  lines <- c(lines, "## 3. Sign-off", "",
             "Christian reviews this report and signs off on Phase 1 lock by appending:",
             "",
             "```",
             "Phase 1 Data Lock approved: <YYYY-MM-DD>",
             "```")

  dir.create(dirname(out_path), recursive = TRUE, showWarnings = FALSE)
  writeLines(lines, out_path)
  out_path
}
