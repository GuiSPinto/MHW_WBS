library(tidyverse)
library(patchwork)
library(here)
source(here("R", "figures_theme.R"))

build_fig_05 <- function() {
  cls <- readr::read_csv(here("outputs", "tables", "record_shattering_classification.csv"),
                          show_col_types = FALSE)
  ns  <- readr::read_csv(here("outputs", "tables", "eva_nonstationary.csv"),
                          show_col_types = FALSE)

  cls <- cls |> dplyr::mutate(series_label = SERIES_LABELS[series_id])

  pa <- ggplot(cls, aes(x = season_year, y = factor(season, levels = rev(SEASON_LEVELS)),
                          fill = factor(classification,
                                         levels = c("normal", "elevated",
                                                    "record_breaking", "record_shattering")))) +
    geom_tile() +
    scale_fill_manual(
      values = c(normal = "grey85", elevated = "#fee08b",
                  record_breaking = "#fc8d59", record_shattering = "#b30000"),
      name = NULL,
      labels = c("normal", "elevated", "record-breaking", "record-shattering")
    ) +
    facet_wrap(~ factor(series_label, levels = SERIES_LABELS), nrow = 4) +
    labs(tag = "a", x = NULL, y = NULL) +
    ncc_theme() +
    theme(legend.position = "right")

  ns <- ns |> dplyr::mutate(series_label = SERIES_LABELS[series_id],
                              significant = .data$p_lrt < 0.05)
  pb <- ggplot(ns, aes(x = factor(season, levels = SEASON_LEVELS), y = mu_slope, fill = significant)) +
    geom_hline(yintercept = 0, linetype = "dashed", colour = "grey50", linewidth = 0.3) +
    geom_col(width = 0.6) +
    scale_fill_manual(values = c(`TRUE` = "#d62728", `FALSE` = "grey80"),
                       labels = c(`TRUE` = "p<0.05", `FALSE` = "n.s."), name = NULL,
                       na.value = "grey60") +
    facet_wrap(~ factor(series_label, levels = SERIES_LABELS), nrow = 2) +
    labs(tag = "b", x = NULL, y = "Non-stat GEV mu slope") +
    ncc_theme() +
    theme(axis.text.x = element_text(angle = 45, hjust = 1),
          panel.spacing.x = grid::unit(3, "mm"))

  pc_series <- "sd22_bottom"; pc_season <- "DJF"
  rep <- cls |> dplyr::filter(series_id == pc_series, season == pc_season) |>
    dplyr::arrange(season_year)
  rs_mode <- if (length(unique(cls$gev_mode))) unique(cls$gev_mode)[1] else "stationary"
  rs_label <- if (rs_mode == "stationary") "baseline-stationary" else "non-stationary"
  pc <- ggplot(rep, aes(x = season_year, y = annual_max_anom)) +
    geom_line(colour = "grey60", linewidth = 0.4) +
    geom_point(aes(colour = classification), size = 1.4) +
    geom_line(aes(y = rl_rs), colour = "#b30000", linetype = "dashed", linewidth = 0.5) +
    scale_colour_manual(
      values = c(normal = "grey60", elevated = "#fee08b",
                  record_breaking = "#fc8d59", record_shattering = "#b30000"),
      labels = c(normal = "normal", elevated = "elevated",
                 record_breaking = "record-breaking", record_shattering = "record-shattering"),
      name = NULL, guide = guide_legend(nrow = 2)
    ) +
    labs(tag = "c", x = NULL, y = "Annual max anom. (degC)",
         subtitle = sprintf("%s %s, %s 100-yr threshold (upper CI) dashed",
                            toupper(sub("_", " ", pc_series)), pc_season, rs_label)) +
    ncc_theme()

  pd <- cls |>
    dplyr::filter(is_shattering) |>
    dplyr::count(series_id, season) |>
    dplyr::mutate(series_label = SERIES_LABELS[series_id]) |>
    ggplot(aes(x = factor(season, levels = SEASON_LEVELS), y = factor(series_label, levels = SERIES_LABELS), fill = n)) +
    geom_tile(colour = "white", linewidth = 0.5) +
    geom_text(aes(label = n), colour = "white", fontface = "bold", size = 2.4) +
    scale_fill_gradient(low = "#fdd49e", high = "#b30000", name = "N", na.value = "grey90",
                        breaks = scales::breaks_width(2)) +
    labs(tag = "d", x = NULL, y = NULL) +
    ncc_theme()

  fig <- (pa | (pb / pc / pd)) + plot_layout(widths = c(1.4, 1))
  save_ncc_figure(fig, "fig_05_record_shattering", width_mm = 183, height_mm = 220)
  fig
}
