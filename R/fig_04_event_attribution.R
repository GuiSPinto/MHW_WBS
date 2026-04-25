library(tidyverse)
library(patchwork)
library(here)
source(here("R", "figures_theme.R"))

build_fig_04 <- function() {
  defrc <- readr::read_csv(here("outputs", "tables", "event_attribution_deforced.csv"),
                            show_col_types = FALSE)
  grid  <- readr::read_csv(here("outputs", "tables", "event_attribution_grid.csv"),
                            show_col_types = FALSE)
  main  <- readr::read_csv(here("outputs", "tables", "event_attribution_main.csv"),
                            show_col_types = FALSE)

  rep <- defrc |> dplyr::filter(series_id == "sd22_bottom")
  pa <- ggplot(rep, aes(x = year)) +
    geom_col(aes(y = e2_cdays), fill = "grey80") +
    geom_line(aes(y = fitted_trend), colour = "#d62728", linewidth = 0.8) +
    geom_line(aes(y = e2_deforced), colour = "#2ca02c", linewidth = 0.5,
              linetype = "dashed") +
    annotate("text", x = 1955, y = max(rep$e2_cdays, na.rm = TRUE),
             label = "GAM trend (red)\nde-forced (green)", hjust = 0, size = 2.3) +
    labs(tag = "a", x = NULL, y = "Cumulative MHW intensity (degC*days)",
         subtitle = "SD22 bottom") +
    ncc_theme()

  pb <- grid |>
    dplyr::mutate(series_label = SERIES_LABELS[series_id]) |>
    ggplot(aes(x = threshold, y = pr, colour = series_id, fill = series_id)) +
    geom_ribbon(aes(ymin = pr_ci_lower, ymax = pr_ci_upper),
                alpha = 0.15, colour = NA) +
    geom_line(linewidth = 0.6) +
    geom_hline(yintercept = 1, linetype = "dashed", colour = "grey50", linewidth = 0.3) +
    scale_colour_manual(values = SERIES_COLOURS, labels = SERIES_LABELS, name = NULL) +
    scale_fill_manual(values = SERIES_COLOURS, guide = "none") +
    labs(tag = "b", x = "E2 threshold (degC*days)", y = "PR") +
    ncc_theme()

  pc <- grid |>
    dplyr::mutate(series_label = SERIES_LABELS[series_id]) |>
    ggplot(aes(x = threshold, y = far, colour = series_id, fill = series_id)) +
    geom_ribbon(aes(ymin = far_ci_lower, ymax = far_ci_upper),
                alpha = 0.15, colour = NA) +
    geom_line(linewidth = 0.6) +
    scale_colour_manual(values = SERIES_COLOURS, labels = SERIES_LABELS, guide = "none") +
    scale_fill_manual(values = SERIES_COLOURS, guide = "none") +
    labs(tag = "c", x = "E2 threshold (degC*days)", y = "FAR") +
    ncc_theme()

  pd <- main |>
    dplyr::mutate(series_label = SERIES_LABELS[series_id]) |>
    ggplot(aes(x = pr, y = factor(series_label, levels = SERIES_LABELS), colour = series_id)) +
    geom_segment(aes(x = 1, xend = pr, yend = series_label), linewidth = 0.5) +
    geom_point(size = 2) +
    geom_text(aes(label = sprintf("FAR=%.2f", far)),
              hjust = -0.2, size = 2.4, vjust = -0.5) +
    scale_colour_manual(values = SERIES_COLOURS, guide = "none") +
    labs(tag = "d", x = "PR at E2 = 150 degC*days", y = NULL) +
    ncc_theme()

  fig <- (pa + pb) / (pc + pd)
  save_ncc_figure(fig, "fig_04_event_attribution", width_mm = 183, height_mm = 150)
  fig
}
