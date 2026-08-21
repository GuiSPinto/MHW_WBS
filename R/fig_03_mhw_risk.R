library(tidyverse)
library(patchwork)
library(here)
source(here("R", "figures_theme.R"))

# Minimal ggplot2 extension for a genuine split violin (reviewer Stage 3,
# Fig. 3c): base ggplot2 has no "side"/"split" argument on geom_violin, so
# this draws each group's density on only its half of the violin. Adapted
# from the standard community geom_split_violin recipe, without a plyr
# dependency.
GeomSplitViolin <- ggplot2::ggproto("GeomSplitViolin", ggplot2::GeomViolin,
  draw_group = function(self, data, ..., draw_quantiles = NULL) {
    data$xminv <- data$x - data$violinwidth * (data$x - data$xmin)
    data$xmaxv <- data$x + data$violinwidth * (data$xmax - data$x)
    grp <- data$group[1]
    newdata <- data
    newdata$x <- if (grp %% 2 == 1) newdata$xminv else newdata$xmaxv
    newdata <- newdata[order(if (grp %% 2 == 1) newdata$y else -newdata$y), ]
    newdata <- rbind(newdata[1, ], newdata, newdata[nrow(newdata), ], newdata[1, ])
    newdata[c(1, nrow(newdata) - 1, nrow(newdata)), "x"] <- round(newdata[1, "x"])
    if (length(draw_quantiles) > 0 && diff(range(data$y)) > 0) {
      quantiles <- ggplot2:::create_quantile_segment_frame(data, draw_quantiles)
      aesthetics <- data[rep(1, nrow(quantiles)), setdiff(names(data), c("x", "y")), drop = FALSE]
      aesthetics$alpha <- rep(1, nrow(quantiles))
      both <- cbind(quantiles, aesthetics)
      quantile_grob <- ggplot2::GeomPath$draw_panel(both, ...)
      ggplot2:::ggname("geom_split_violin",
                       grid::grobTree(ggplot2::GeomPolygon$draw_panel(newdata, ...), quantile_grob))
    } else {
      ggplot2:::ggname("geom_split_violin", ggplot2::GeomPolygon$draw_panel(newdata, ...))
    }
  }
)
geom_split_violin <- function(mapping = NULL, data = NULL, stat = "ydensity",
                              position = "identity", ..., draw_quantiles = NULL,
                              trim = TRUE, scale = "area", na.rm = FALSE,
                              show.legend = NA, inherit.aes = TRUE) {
  ggplot2::layer(data = data, mapping = mapping, stat = stat, geom = GeomSplitViolin,
                position = position, show.legend = show.legend, inherit.aes = inherit.aes,
                params = list(trim = trim, scale = scale, draw_quantiles = draw_quantiles,
                              na.rm = na.rm, ...))
}

build_fig_03 <- function() {
  prob <- readr::read_csv(here("outputs", "tables", "probabilistic_attribution.csv"),
                           show_col_types = FALSE)
  mhw_attr <- readr::read_csv(here("outputs", "tables", "mhw_pre_post_toe.csv"),
                                show_col_types = FALSE)
  events <- readr::read_csv(here("outputs", "tables", "mhw_events.csv"),
                              show_col_types = FALSE)
  rl <- readr::read_csv(here("outputs", "tables", "eva_return_levels.csv"),
                          show_col_types = FALSE)
  maxima_pos <- readr::read_csv(here("outputs", "tables", "eva_plotting_positions.csv"),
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
                  rate_pre_per_year, rate_post_per_year, risk_ratio) |>
    tidyr::pivot_longer(c("rate_pre_per_year", "rate_post_per_year"),
                         names_to = "period", values_to = "rate") |>
    dplyr::mutate(period = ifelse(period == "rate_pre_per_year", "pre-ToE", "post-ToE"),
                  series_label = SERIES_LABELS[series_id])
  # Risk-ratio annotation above each bar pair (reviewer Stage 3): lets a
  # reader check the figure directly against Extended Data Table 2.
  rr_label <- mhw_long |>
    dplyr::group_by(series_label, risk_ratio) |>
    dplyr::summarise(y = max(rate, na.rm = TRUE) * 1.08, .groups = "drop") |>
    dplyr::mutate(label = sprintf("%.2f×", risk_ratio))
  pb <- ggplot(mhw_long, aes(x = factor(series_label, levels = SERIES_LABELS),
                                y = rate, fill = period)) +
    geom_col(position = "dodge", width = 0.7) +
    geom_text(data = rr_label, aes(x = series_label, y = y, label = label),
             inherit.aes = FALSE, size = 2.4, vjust = 0) +
    scale_fill_manual(values = c("pre-ToE" = "grey60", "post-ToE" = "#d62728"), name = NULL) +
    scale_y_continuous(expand = expansion(mult = c(0.02, 0.12))) +
    labs(tag = "b", x = NULL, y = "MHW events / year") +
    ncc_theme() +
    theme(axis.text.x = element_text(angle = 25, hjust = 1))

  events2 <- events |>
    dplyr::left_join(mhw_attr |> dplyr::select(series_id, toe_year), by = "series_id") |>
    dplyr::mutate(year = lubridate::year(date_start),
                  period = factor(ifelse(year < toe_year, "pre-ToE", "post-ToE"),
                                  levels = c("pre-ToE", "post-ToE")),
                  series_label = SERIES_LABELS[series_id])
  pc <- ggplot(events2, aes(x = factor(series_label, levels = SERIES_LABELS),
                              y = duration, fill = period)) +
    geom_split_violin(trim = TRUE, alpha = 0.7, draw_quantiles = c(0.25, 0.5, 0.75)) +
    scale_fill_manual(values = c("pre-ToE" = "grey60", "post-ToE" = "#d62728"), name = NULL) +
    scale_y_log10() +
    labs(tag = "c", x = NULL, y = "MHW duration (days, log)",
         subtitle = "Split violin; lines = 25/50/75th pct") +
    ncc_theme() +
    theme(axis.text.x = element_text(angle = 25, hjust = 1))

  rl2 <- rl |> dplyr::mutate(series_label = SERIES_LABELS[series_id])
  # Observed annual maxima at their Gringorten plotting positions, NOT at
  # the fitted curve's own return-period ticks (reviewer Stage 3): this is
  # what makes the scatter an independent fit diagnostic.
  pos2 <- maxima_pos |> dplyr::mutate(series_label = SERIES_LABELS[series_id])
  pd <- rl2 |>
    ggplot(aes(x = return_period, y = return_level,
               colour = factor(season, levels = SEASON_LEVELS))) +
    geom_ribbon(aes(ymin = ci_lower, ymax = ci_upper,
                    fill = factor(season, levels = SEASON_LEVELS)),
               alpha = 0.15, colour = NA) +
    geom_line(linewidth = 0.6) +
    geom_point(data = pos2,
              aes(x = empirical_return_period, y = annual_max_anom,
                  colour = factor(season, levels = SEASON_LEVELS)),
              size = 0.9, alpha = 0.6, inherit.aes = FALSE) +
    scale_x_log10() +
    scale_colour_manual(values = SEASON_COLOURS, name = NULL) +
    scale_fill_manual(values = SEASON_COLOURS, guide = "none") +
    facet_wrap(~ factor(series_label, levels = SERIES_LABELS), nrow = 1) +
    labs(tag = "d", x = "Return period (years, log)",
         y = "Return level (degC anomaly)",
         subtitle = "Points: observed maxima (Gringorten positions). Ribbon: 95% CI.") +
    ncc_theme()

  fig <- (pa / pb / pc) | pd
  fig <- fig + plot_layout(widths = c(1, 1.2))
  save_ncc_figure(fig, "fig_03_mhw_risk", width_mm = 183, height_mm = 200)
  fig
}
