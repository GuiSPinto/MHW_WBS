library(tidyverse)
library(here)

`%||%` <- function(a, b) if (is.null(a) || (length(a) == 1 && is.na(a))) b else a

render_mhw_attribution_report <- function(mhw_df, out_path) {
  lines <- c(
    "# MHW Attribution Report (pre/post-ToE)",
    "",
    sprintf("**Generated:** %s", format(Sys.time(), "%Y-%m-%d %H:%M:%S %Z")),
    "",
    "Per-series risk ratio + duration change comparing MHW events before vs after",
    "the median ToE year for that series.",
    "",
    "| Series | Median ToE | Pre events | Post events | RR | FAR | Mean dur pre (d) | Mean dur post (d) | Δ dur (%) |",
    "|---|---|---|---|---|---|---|---|---|"
  )
  for (i in seq_len(nrow(mhw_df))) {
    r <- mhw_df[i, ]
    fmt <- function(x) ifelse(is.na(x), "—", sprintf("%.2f", x))
    fmt1 <- function(x) ifelse(is.na(x), "—", sprintf("%.1f", x))
    lines <- c(lines, sprintf("| %s | %s | %s | %s | %s | %s | %s | %s | %s |",
                              r$series_id,
                              ifelse(is.na(r$toe_year), "—", as.character(as.integer(r$toe_year))),
                              ifelse(is.na(r$n_events_pre), "—", as.character(r$n_events_pre)),
                              ifelse(is.na(r$n_events_post), "—", as.character(r$n_events_post)),
                              fmt(r$risk_ratio),
                              fmt(r$far),
                              fmt1(r$mean_duration_pre),
                              fmt1(r$mean_duration_post),
                              fmt1(r$duration_change_pct)))
  }
  dir.create(dirname(out_path), recursive = TRUE, showWarnings = FALSE)
  writeLines(lines, out_path)
  out_path
}
