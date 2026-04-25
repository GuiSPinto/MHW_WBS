library(tidyverse)
library(here)

render_event_attribution_report <- function(ea_result, out_path) {
  lines <- c(
    "# Event Attribution Report",
    "",
    sprintf("**Generated:** %s", format(Sys.time(), "%Y-%m-%d %H:%M:%S %Z")),
    "",
    "Method: GAM with smooth s(year, k=8), REML; de-forced residuals + early-period",
    "(1982–2000) mean as counterfactual; bootstrap (n=5000) PR/FAR with",
    "Haldane-Anscombe continuity correction; factual period 2014–2024.",
    "",
    "## 1. Headline: PR + FAR at E2 = 150 °C-days",
    "",
    "| Series | x factual | x counterfactual | PR | 95% PR CI | FAR | 95% FAR CI |",
    "|---|---|---|---|---|---|---|"
  )
  for (i in seq_len(nrow(ea_result$main))) {
    r <- ea_result$main[i, ]
    lines <- c(lines, sprintf("| %s | %d | %d | %.2f | [%.2f, %.2f] | %.3f | [%.3f, %.3f] |",
                              r$series_id, as.integer(r$x_factual),
                              as.integer(r$x_counterfactual),
                              r$pr, r$pr_ci_lower, r$pr_ci_upper,
                              r$far, r$far_ci_lower, r$far_ci_upper))
  }

  lines <- c(lines, "",
             "## 2. Threshold sensitivity (E2 = 60 to 200 °C-days, step 10)",
             "",
             "Per series: how PR + FAR vary across thresholds.",
             "")

  by_series <- split(ea_result$grid, ea_result$grid$series_id)
  for (sid in names(by_series)) {
    g <- by_series[[sid]]
    lines <- c(lines, sprintf("### %s", sid), "",
               "| Threshold | PR | FAR |", "|---|---|---|")
    for (i in seq_len(nrow(g))) {
      lines <- c(lines, sprintf("| %d | %.2f | %.3f |",
                                as.integer(g$threshold[i]), g$pr[i], g$far[i]))
    }
    lines <- c(lines, "")
  }

  dir.create(dirname(out_path), recursive = TRUE, showWarnings = FALSE)
  writeLines(lines, out_path)
  out_path
}
