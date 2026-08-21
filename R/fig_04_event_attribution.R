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

  grid <- grid |>
    dplyr::mutate(series_label = factor(SERIES_LABELS[series_id], levels = SERIES_LABELS))

  pb <- ggplot(grid, aes(x = threshold, y = pr)) +
    geom_ribbon(aes(ymin = pr_ci_lower, ymax = pr_ci_upper, fill = series_id),
                alpha = 0.2, colour = NA) +
    geom_line(aes(colour = series_id), linewidth = 0.6) +
    geom_hline(yintercept = 1, linetype = "dashed", colour = "grey50", linewidth = 0.3) +
    facet_wrap(~ series_label, nrow = 2, scales = "free_y") +
    scale_colour_manual(values = SERIES_COLOURS, guide = "none") +
    scale_fill_manual(values = SERIES_COLOURS, guide = "none") +
    labs(tag = "b", x = "E2 threshold (degC*days)", y = "PR") +
    ncc_theme()

  pc <- ggplot(grid, aes(x = threshold, y = far)) +
    geom_ribbon(aes(ymin = far_ci_lower, ymax = far_ci_upper, fill = series_id),
                alpha = 0.2, colour = NA) +
    geom_line(aes(colour = series_id), linewidth = 0.6) +
    facet_wrap(~ series_label, nrow = 2) +
    scale_colour_manual(values = SERIES_COLOURS, guide = "none") +
    scale_fill_manual(values = SERIES_COLOURS, guide = "none") +
    labs(tag = "c", x = "E2 threshold (degC*days)", y = "FAR") +
    ncc_theme()

  # reversed levels: a discrete ggplot y-axis places the first factor level
  # at the bottom, so matching panel b/c's reading order (SD22 surface ->
  # SD24 bottom, top-left to bottom-right) top-to-bottom here needs the
  # reverse (reviewer Stage 3: "series ordering reversed vs 4b/4c").
  pd <- main |>
    dplyr::mutate(series_label = factor(SERIES_LABELS[series_id], levels = rev(SERIES_LABELS))) |>
    ggplot(aes(x = pr, y = series_label, colour = series_id)) +
    geom_vline(xintercept = 1, linetype = "dashed", colour = "grey50", linewidth = 0.3) +
    geom_errorbarh(aes(xmin = pr_ci_lower, xmax = pr_ci_upper),
                   height = 0.22, linewidth = 0.4) +
    geom_point(size = 2) +
    geom_text(aes(label = sprintf("FAR=%.2f", far)), vjust = -1.1, size = 2.2) +
    scale_colour_manual(values = SERIES_COLOURS, guide = "none") +
    scale_x_continuous(expand = expansion(mult = c(0.03, 0.08))) +
    scale_y_discrete(expand = expansion(add = c(0.6, 0.9))) +
    labs(tag = "d", x = "PR at E2 = 150 degC*days (95% CI)", y = NULL) +
    ncc_theme()

  fig <- (pa + pb) / (pc + pd)
  save_ncc_figure(fig, "fig_04_event_attribution", width_mm = 183, height_mm = 180)
  fig
}
