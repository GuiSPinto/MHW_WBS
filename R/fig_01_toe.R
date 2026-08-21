library(tidyverse)
library(patchwork)
library(here)
source(here("R", "figures_theme.R"))

build_fig_01 <- function() {
  toe_pri <- readr::read_csv(here("outputs", "tables", "toe_results_primary.csv"),
                              show_col_types = FALSE) |>
    dplyr::mutate(baseline = "1950-1985")
  seasonal <- readr::read_csv(here("outputs", "tables", "seasonal_means.csv"),
                               show_col_types = FALSE)
  toe_sweep <- readr::read_csv(here("outputs", "tables", "toe_endyear_sweep.csv"),
                                show_col_types = FALSE)

  pa <- ggplot(toe_pri, aes(x = factor(season, levels = SEASON_LEVELS),
                              y = factor(series_id, levels = names(SERIES_LABELS)),
                              fill = toe_year)) +
    geom_tile(colour = "white", linewidth = 0.5) +
    geom_text(aes(label = ifelse(is.na(toe_year), "n.e.", as.character(toe_year))),
              size = 2.2, colour = "white", fontface = "bold") +
    scale_fill_viridis_c(option = "plasma", direction = -1, na.value = "grey70",
                         name = "ToE year",
                         breaks = scales::breaks_width(5),
                         labels = scales::label_number(accuracy = 1, big.mark = ""),
                         guide = guide_colourbar(barwidth = grid::unit(32, "mm"),
                                                 barheight = grid::unit(2.5, "mm"),
                                                 title.vjust = 1)) +
    scale_y_discrete(labels = SERIES_LABELS) +
    labs(tag = "a", x = NULL, y = NULL) +
    ncc_theme()

  rep <- seasonal |> dplyr::filter(series_id == "sd22_bottom", season == "JJA") |>
    dplyr::arrange(season_year)
  lo <- stats::lowess(rep$season_year, rep$mean_temp_c, f = 0.15)
  bs <- toe_pri |> dplyr::filter(series_id == "sd22_bottom", season == "JJA")
  threshold <- bs$baseline_mean + 2 * bs$baseline_sd

  pb <- ggplot(rep, aes(x = season_year)) +
    annotate("rect", xmin = -Inf, xmax = Inf,
             ymin = bs$baseline_mean - 2 * bs$baseline_sd,
             ymax = bs$baseline_mean + 2 * bs$baseline_sd,
             fill = "grey85", alpha = 0.5) +
    geom_point(aes(y = mean_temp_c), size = 0.6, colour = "grey60") +
    geom_line(data = data.frame(year = lo$x, signal = lo$y),
              aes(x = year, y = signal), colour = SERIES_COLOURS["sd22_bottom"], linewidth = 0.8) +
    geom_hline(yintercept = threshold, linetype = "dashed", colour = "darkred", linewidth = 0.4) +
    geom_vline(xintercept = bs$toe_year, colour = "darkred", linewidth = 0.4) +
    annotate("text", x = bs$toe_year + 1, y = threshold + 0.2,
             label = sprintf("ToE = %d", as.integer(bs$toe_year)),
             colour = "darkred", size = 2.5, hjust = 0) +
    labs(tag = "b", x = NULL, y = "JJA mean T (degC)",
         subtitle = "SD22 bottom, JJA") +
    ncc_theme()

  pc <- toe_pri |>
    ggplot(aes(x = factor(season, levels = SEASON_LEVELS), y = snr, fill = series_id)) +
    geom_col(position = position_dodge(width = 0.8), width = 0.7) +
    geom_hline(yintercept = 2, linetype = "dashed", colour = "grey40", linewidth = 0.3) +
    scale_fill_manual(values = SERIES_COLOURS, labels = SERIES_LABELS, name = NULL) +
    labs(tag = "c", x = NULL, y = "SNR (2015-2024)") +
    ncc_theme()

  # Panel d: ToE as a continuous function of the baseline end-year (start fixed at
  # 1950), replacing the old three-discrete-baseline comparison. A line breaks where
  # a combination is no longer emerged at that end-year; the annotation reports how
  # many of the 16 series-season combinations are emerged at the sweep's extremes.
  n_emerged_lo <- sum(!is.na(toe_sweep$toe_year[toe_sweep$baseline_end == min(toe_sweep$baseline_end)]))
  n_emerged_hi <- sum(!is.na(toe_sweep$toe_year[toe_sweep$baseline_end == max(toe_sweep$baseline_end)]))
  n_total_combos <- dplyr::n_distinct(toe_sweep$series_id, toe_sweep$season)

  pd <- toe_sweep |>
    dplyr::filter(!is.na(toe_year)) |>
    ggplot(aes(x = baseline_end, y = toe_year,
               colour = factor(season, levels = SEASON_LEVELS),
               group = interaction(series_id, season))) +
    geom_line(linewidth = 0.5, alpha = 0.85) +
    geom_point(size = 0.8, alpha = 0.85) +
    scale_colour_manual(values = SEASON_COLOURS, name = NULL) +
    facet_wrap(~ factor(series_id, levels = names(SERIES_LABELS)),
               labeller = labeller(.default = function(x) SERIES_LABELS[x])) +
    labs(tag = "d", x = "Baseline end-year (start fixed at 1950)", y = "ToE year",
         subtitle = sprintf("n emerged at end-year %d vs. %d: %d/%d vs. %d/%d",
                             min(toe_sweep$baseline_end), max(toe_sweep$baseline_end),
                             n_emerged_lo, n_total_combos, n_emerged_hi, n_total_combos)) +
    ncc_theme() +
    theme(plot.subtitle = element_text(size = 6.5))

  fig <- (pa + pb) / (pc + pd) + plot_layout(heights = c(1, 1.2))
  save_ncc_figure(fig, "fig_01_toe", width_mm = 183, height_mm = 160)
  fig
}
