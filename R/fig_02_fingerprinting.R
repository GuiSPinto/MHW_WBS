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
    ggplot(aes(x = season, y = factor(series_label, levels = SERIES_LABELS),
               fill = gamma)) +
    geom_tile(colour = "white", linewidth = 0.4) +
    scale_fill_gradient2(low = "#3b4cc0", mid = "white", high = "#b40426",
                          midpoint = 0, na.value = "grey80",
                          name = "gamma") +
    facet_wrap(~ driver, nrow = 1) +
    labs(tag = "b", x = NULL, y = NULL) +
    ncc_theme()

  pc <- cf |>
    dplyr::filter(year >= 1980) |>
    ggplot(aes(x = year, y = attributable_days, colour = series_id)) +
    geom_line(linewidth = 0.5, alpha = 0.85) +
    geom_smooth(method = "loess", span = 0.4, se = FALSE, linewidth = 0.7,
                show.legend = FALSE) +
    scale_colour_manual(values = SERIES_COLOURS, labels = SERIES_LABELS, name = NULL) +
    labs(tag = "c", x = NULL, y = "Attributable MHW days/yr",
         subtitle = "GMST + AMO removed via DLM gamma") +
    ncc_theme()

  cf_summary <- cf |>
    dplyr::group_by(year) |>
    dplyr::summarise(obs = mean(obs_mhw_days, na.rm = TRUE),
                     counterfactual = mean(cf_mhw_days, na.rm = TRUE),
                     .groups = "drop") |>
    tidyr::pivot_longer(c("obs", "counterfactual"), names_to = "scenario",
                         values_to = "mhw_days")
  pd <- ggplot(cf_summary, aes(x = year, y = mhw_days, colour = scenario)) +
    geom_line(linewidth = 0.6) +
    scale_colour_manual(values = c(obs = "#d62728", counterfactual = "grey50"),
                         labels = c("Observed", "Counterfactual"), name = NULL) +
    labs(tag = "d", x = NULL, y = "MHW days/yr (mean across series)") +
    ncc_theme()

  fig <- (pa + pb) / (pc + pd) + plot_layout(heights = c(1, 1))
  save_ncc_figure(fig, "fig_02_fingerprinting", width_mm = 183, height_mm = 160)
  fig
}
