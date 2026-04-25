library(tidyverse)
library(here)

render_probabilistic_report <- function(prob_df, out_path) {
  lines <- c(
    "# Probabilistic Attribution Report",
    "",
    sprintf("**Generated:** %s", format(Sys.time(), "%Y-%m-%d %H:%M:%S %Z")),
    "",
    "## PR / FAR per series (90th percentile of 1950–1970 baseline)",
    "Reference: 1950–1970, current: 2010–2024.",
    "",
    "| Series | Threshold (°C) | P0 | P1 | PR | 90% PR CI | FAR | KS p |",
    "|---|---|---|---|---|---|---|---|"
  )
  for (i in seq_len(nrow(prob_df))) {
    r <- prob_df[i, ]
    lines <- c(lines, sprintf("| %s | %.2f | %.4f | %.4f | %.2f | [%.2f, %.2f] | %.3f | %.2e |",
                              r$series_id, r$threshold,
                              r$p0, r$p1, r$pr,
                              r$pr_ci_lower, r$pr_ci_upper,
                              r$far, r$ks_pvalue))
  }
  lines <- c(lines, "",
             "**Note on outline divergence:** This is an unconditional (year-round) PR.",
             "The values in `paper_outline.md` (PR 7.7–9.8) likely came from a seasonal-",
             "conditional analysis. Manuscript narrative §2.3 will be updated.")
  dir.create(dirname(out_path), recursive = TRUE, showWarnings = FALSE)
  writeLines(lines, out_path)
  out_path
}
