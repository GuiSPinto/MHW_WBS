library(tidyverse)
library(patchwork)
library(here)
source(here("R", "figures_theme.R"))

build_fig_02 <- function() {
  dlm_seas <- readr::read_csv(here("outputs", "tables", "fingerprinting_dlm_seasonal.csv"),
                               show_col_types = FALSE)
  dlm_summ <- readr::read_csv(here("outputs", "tables", "fingerprinting_dlm_seasonal_summary.csv"),
                               show_col_types = FALSE)
  cf <- readr::read_csv(here("outputs", "tables", "counterfactual_summary.csv"),
                         show_col_types = FALSE)

  pa <- dlm_summ |>
    dplyr::mutate(series_label = SERIES_LABELS[series_id]) |>
    ggplot(aes(x = gamma_median_seasons, y = series_label, colour = driver)) +
    geom_vline(xintercept = 0, linetype = "dashed", colour = "grey50", linewidth = 0.3) +
    geom_errorbarh(aes(xmin = gamma_min_seasons, xmax = gamma_max_seasons),
                   height = 0.2, position = position_dodge(width = 0.6)) +
    geom_point(size = 1.6, position = position_dodge(width = 0.6)) +
    scale_colour_brewer(palette = "Dark2") +
    labs(tag = "a", x = "DLM gamma (median across seasons; range bars)", y = NULL,
         subtitle = "Seasonal DLM scaling factors") +
    ncc_theme()

  pb <- dlm_seas |>
    dplyr::mutate(series_label = SERIES_LABELS[series_id]) |>
    ggplot(aes(x = factor(season, levels = SEASON_LEVELS),
               y = factor(series_label, levels = SERIES_LABELS),
               fill = gamma)) +
    geom_tile(colour = "white", linewidth = 0.4) +
    scale_fill_gradient2(low = "#3b4cc0", mid = "white", high = "#b40426",
                          midpoint = 0, na.value = "grey80",
                          name = "gamma", breaks = c(0, 1, 2),
                          guide = guide_colourbar(barwidth = grid::unit(30, "mm"),
                                                  barheight = grid::unit(2.5, "mm"),
                                                  title.vjust = 1)) +
    facet_wrap(~ driver, nrow = 1) +
    labs(tag = "b", x = NULL, y = NULL) +
    ncc_theme() +
    theme(axis.text.x = element_text(angle = 45, hjust = 1),
          panel.spacing.x = grid::unit(4, "mm"))

  cf_decade <- cf |>
    dplyr::filter(year >= 1980) |>
    dplyr::mutate(decade = paste0(floor(year / 10) * 10, "s")) |>
    dplyr::group_by(series_id, decade) |>
    dplyr::summarise(mean_attr = mean(attributable_days, na.rm = TRUE), .groups = "drop")
  pc <- ggplot(cf_decade, aes(x = decade, y = mean_attr, fill = series_id)) +
    geom_col(position = position_dodge(width = 0.8), width = 0.75) +
    scale_fill_manual(values = SERIES_COLOURS, labels = SERIES_LABELS, name = NULL) +
    labs(tag = "c", x = NULL, y = "Attributable MHW days/yr",
         subtitle = "Mean per decade (GMST + AMO removed)") +
    ncc_theme()

  cf_summary <- cf |>
    dplyr::group_by(year) |>
    dplyr::summarise(obs_mean = mean(obs_mhw_days, na.rm = TRUE),
                     obs_sd   = sd(obs_mhw_days, na.rm = TRUE),
                     cf_mean  = mean(cf_mhw_days, na.rm = TRUE),
                     cf_sd    = sd(cf_mhw_days, na.rm = TRUE),
                     .groups = "drop")
  cf_long <- dplyr::bind_rows(
    dplyr::transmute(cf_summary, year, scenario = "Observed",
                     mean = obs_mean, sd = obs_sd),
    dplyr::transmute(cf_summary, year, scenario = "Counterfactual",
                     mean = cf_mean, sd = cf_sd)
  ) |>
    dplyr::mutate(scenario = factor(scenario, levels = c("Observed", "Counterfactual")))
  pd <- ggplot(cf_long, aes(x = year, y = mean, colour = scenario, fill = scenario)) +
    geom_ribbon(aes(ymin = mean - sd, ymax = mean + sd), colour = NA, alpha = 0.2) +
    geom_line(linewidth = 0.6) +
    scale_colour_manual(values = c(Observed = "#d62728", Counterfactual = "grey50"),
                         name = NULL) +
    scale_fill_manual(values = c(Observed = "#d62728", Counterfactual = "grey50"),
                       name = NULL) +
    labs(tag = "d", x = NULL, y = "MHW days/yr (mean across series)") +
    ncc_theme()

  fig <- (pa + pb) / (pc + pd) + plot_layout(heights = c(1, 1))
  save_ncc_figure(fig, "fig_02_fingerprinting", width_mm = 183, height_mm = 160)
  fig
}
