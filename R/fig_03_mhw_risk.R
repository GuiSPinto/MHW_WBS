library(tidyverse)
library(patchwork)
library(here)
source(here("R", "figures_theme.R"))

build_fig_03 <- function() {
  prob <- readr::read_csv(here("outputs", "tables", "probabilistic_attribution.csv"),
                           show_col_types = FALSE)
  mhw_attr <- readr::read_csv(here("outputs", "tables", "mhw_pre_post_toe.csv"),
                                show_col_types = FALSE)
  events <- readr::read_csv(here("outputs", "tables", "mhw_events.csv"),
                              show_col_types = FALSE)
  rl <- readr::read_csv(here("outputs", "tables", "eva_return_levels.csv"),
                          show_col_types = FALSE)

  pa <- prob |>
    dplyr::mutate(series_label = SERIES_LABELS[series_id]) |>
    ggplot(aes(x = pr, y = series_label, colour = series_id)) +
    geom_vline(xintercept = 1, linetype = "dashed", colour = "grey50", linewidth = 0.3) +
    geom_errorbarh(aes(xmin = pr_ci_lower, xmax = pr_ci_upper), height = 0.2) +
    geom_point(size = 2) +
    scale_colour_manual(values = SERIES_COLOURS, guide = "none") +
    labs(tag = "a", x = "Probability ratio (PR)",
         y = NULL, subtitle = "1950-1970 vs 2010-2024 baseline 90th%") +
    ncc_theme()

  mhw_long <- mhw_attr |>
    dplyr::select(series_id, n_events_pre, n_events_post,
                  rate_pre_per_year, rate_post_per_year) |>
    tidyr::pivot_longer(c("rate_pre_per_year", "rate_post_per_year"),
                         names_to = "period", values_to = "rate") |>
    dplyr::mutate(period = ifelse(period == "rate_pre_per_year", "pre-ToE", "post-ToE"),
                  series_label = SERIES_LABELS[series_id])
  pb <- ggplot(mhw_long, aes(x = factor(series_label, levels = SERIES_LABELS),
                                y = rate, fill = period)) +
    geom_col(position = "dodge", width = 0.7) +
    scale_fill_manual(values = c("pre-ToE" = "grey60", "post-ToE" = "#d62728"), name = NULL) +
    labs(tag = "b", x = NULL, y = "MHW events / year") +
    ncc_theme() +
    theme(axis.text.x = element_text(angle = 25, hjust = 1))

  events2 <- events |>
    dplyr::left_join(mhw_attr |> dplyr::select(series_id, toe_year), by = "series_id") |>
    dplyr::mutate(year = lubridate::year(date_start),
                  period = ifelse(year < toe_year, "pre-ToE", "post-ToE"),
                  series_label = SERIES_LABELS[series_id])
  pc <- ggplot(events2, aes(x = factor(series_label, levels = SERIES_LABELS),
                              y = duration, fill = period)) +
    geom_violin(scale = "width", trim = TRUE, alpha = 0.7) +
    scale_fill_manual(values = c("pre-ToE" = "grey60", "post-ToE" = "#d62728"), name = NULL) +
    scale_y_log10() +
    labs(tag = "c", x = NULL, y = "MHW duration (days, log)") +
    ncc_theme() +
    theme(axis.text.x = element_text(angle = 25, hjust = 1))

  pd <- rl |>
    dplyr::mutate(series_label = SERIES_LABELS[series_id]) |>
    ggplot(aes(x = return_period, y = return_level,
               colour = factor(season, levels = SEASON_LEVELS))) +
    geom_line(linewidth = 0.6) +
    geom_point(size = 1.2) +
    scale_x_log10() +
    scale_colour_manual(values = SEASON_COLOURS, name = NULL) +
    facet_wrap(~ factor(series_label, levels = SERIES_LABELS), nrow = 1) +
    labs(tag = "d", x = "Return period (years, log)",
         y = "Return level (degC anomaly)") +
    ncc_theme()

  fig <- (pa / pb / pc) | pd
  fig <- fig + plot_layout(widths = c(1, 1.2))
  save_ncc_figure(fig, "fig_03_mhw_risk", width_mm = 183, height_mm = 200)
  fig
}
