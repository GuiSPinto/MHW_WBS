library(tidyverse)
library(here)

`%||%` <- function(a, b) if (is.null(a) || (length(a) == 1 && is.na(a))) b else a

render_eva_report <- function(eva_result, out_path) {
  rl <- eva_result$return_levels
  ns <- eva_result$nonstationary
  cl <- eva_result$classification

  lines <- c(
    "# Extreme Value Analysis Report",
    "",
    sprintf("**Generated:** %s", format(Sys.time(), "%Y-%m-%d %H:%M:%S %Z")),
    "",
    "## 1. Return levels (stationary GEV, °C anomaly)",
    "",
    "| Series | Season | RP=10 | RP=100 | RP=1000 |",
    "|---|---|---|---|---|"
  )
  by_combo <- split(rl, list(rl$series_id, rl$season), drop = TRUE)
  for (gn in names(by_combo)) {
    g <- by_combo[[gn]]
    rl10  <- g$return_level[g$return_period == 10]
    rl100 <- g$return_level[g$return_period == 100]
    rl1k  <- g$return_level[g$return_period == 1000]
    sid <- g$series_id[1]; ssn <- g$season[1]
    lines <- c(lines, sprintf("| %s | %s | %.2f | %.2f | %.2f |", sid, ssn, rl10, rl100, rl1k))
  }

  lines <- c(lines, "",
             "## 2. Non-stationary GEV (location ~ year)",
             "",
             "| Series | Season | μ slope | LRT p | AIC stat | AIC ns |",
             "|---|---|---|---|---|---|")
  for (i in seq_len(nrow(ns))) {
    r <- ns[i, ]
    lines <- c(lines, sprintf("| %s | %s | %s | %s | %s | %s |",
                              r$series_id, r$season,
                              ifelse(is.na(r$mu_slope), "—", sprintf("%.4f", r$mu_slope)),
                              ifelse(is.na(r$p_lrt), "—", sprintf("%.3f", r$p_lrt)),
                              ifelse(is.na(r$aic_stationary), "—", sprintf("%.1f", r$aic_stationary)),
                              ifelse(is.na(r$aic_ns), "—", sprintf("%.1f", r$aic_ns))))
  }

  lines <- c(lines, "",
             "## 3. Record-shattering counts (RP ≥ 1000 yr under non-stationary GEV)",
             "",
             "| Series | Season | N record-shattering | N record-breaking |",
             "|---|---|---|---|")
  by_combo2 <- split(cl, list(cl$series_id, cl$season), drop = TRUE)
  for (gn in names(by_combo2)) {
    g <- by_combo2[[gn]]
    sid <- g$series_id[1]; ssn <- g$season[1]
    lines <- c(lines, sprintf("| %s | %s | %d | %d |",
                              sid, ssn,
                              sum(g$is_shattering, na.rm = TRUE),
                              sum(g$is_breaking, na.rm = TRUE)))
  }

  lines <- c(lines, "",
             "**Note:** Non-stationary classification raises the 1000-yr return level over",
             "time, so post-trend extremes are evaluated against an elevated threshold.",
             "This is methodologically honest (per spec §3) and produces fewer record-",
             "shattering classifications than the stationary baseline. Stationary classification",
             "is retained as Extended Data sensitivity.")

  dir.create(dirname(out_path), recursive = TRUE, showWarnings = FALSE)
  writeLines(lines, out_path)
  out_path
}
