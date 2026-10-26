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
  baseline_end <- yaml::read_yaml(here("config", "parameters.yml"))$baselines$primary[2]

  pa <- ggplot(cls, aes(x = season_year, y = factor(season, levels = rev(SEASON_LEVELS)),
                          fill = factor(classification,
                                         levels = c("normal", "elevated",
                                                    "record_breaking", "record_shattering")))) +
    geom_tile() +
    # Dashed line at the end of the 1950-1985 baseline: record-breaking and
    # record-shattering are only assigned to the right of it; to the left,
    # "elevated" just means above the baseline 10-year return level.
    geom_vline(xintercept = baseline_end + 0.5, linetype = "dashed",
               colour = "grey20", linewidth = 0.35) +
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

  # Fill encodes dAIC = AIC_ns - AIC_stat. The LRT is significant (p<0.05) in
  # all 16 combinations, so a significant/n.s. fill would be one uninformative
  # colour. For nested models differing by one parameter dAIC = 2 - D, so AIC
  # and the LRT necessarily agree here (dAIC < 0 favours the trend model);
  # what varies is the strength of support, which the continuous fill shows.
  # (An earlier version had a sign error in AIC and showed dAIC > 0 throughout.)
  ns <- ns |> dplyr::mutate(series_label = SERIES_LABELS[series_id],
                              aic_gap = .data$aic_ns - .data$aic_stationary)
  pb <- ggplot(ns, aes(x = factor(season, levels = SEASON_LEVELS), y = mu_slope, fill = aic_gap)) +
    geom_hline(yintercept = 0, linetype = "dashed", colour = "grey50", linewidth = 0.3) +
    geom_col(width = 0.6) +
    scale_fill_viridis_c(option = "magma", direction = 1, end = 0.9,
                         name = "ΔAIC (non-stat − stat)",
                         guide = guide_colourbar(title.position = "top")) +
    facet_wrap(~ factor(series_label, levels = SERIES_LABELS), nrow = 2) +
    labs(tag = "b", x = NULL, y = "Non-stat GEV mu slope",
         subtitle = "16/16: LRT p<0.05 and AIC favours trend model") +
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

  # Complete (series x season) grid with explicit zeros (reviewer Stage 3):
  # counting only combinations with >=1 shattering event left the other 7 of
  # 16 combinations absent from the data entirely, rendering as blank tiles
  # rather than visible zeros.
  all_combos <- tidyr::expand_grid(series_id = names(SERIES_LABELS), season = SEASON_LEVELS)
  shatter_counts <- cls |>
    dplyr::filter(is_shattering) |>
    dplyr::count(series_id, season)
  pd <- all_combos |>
    dplyr::left_join(shatter_counts, by = c("series_id", "season")) |>
    dplyr::mutate(n = tidyr::replace_na(n, 0L),
                  series_label = SERIES_LABELS[series_id]) |>
    ggplot(aes(x = factor(season, levels = SEASON_LEVELS), y = factor(series_label, levels = SERIES_LABELS), fill = n)) +
    geom_tile(colour = "white", linewidth = 0.5) +
    geom_text(aes(label = n, colour = n == 0), fontface = "bold", size = 2.4, show.legend = FALSE) +
    scale_fill_gradient(low = "#fdd49e", high = "#b30000", name = "N",
                        breaks = scales::breaks_width(2)) +
    scale_colour_manual(values = c(`TRUE` = "grey40", `FALSE` = "white"), guide = "none") +
    labs(tag = "d", x = NULL, y = NULL) +
    ncc_theme()

  fig <- (pa | (pb / pc / pd)) + plot_layout(widths = c(1.4, 1))
  save_ncc_figure(fig, "fig_05_record_shattering", width_mm = 183, height_mm = 220)
  fig
}
