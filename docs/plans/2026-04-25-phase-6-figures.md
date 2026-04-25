# NCC Pipeline — Plan 6: Publication Figures

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Produce 5 main figures (Fig 1–5) + supporting Extended Data figures from locked numbers and tables. NCC spec: PDF + 600 dpi PNG, single column 89 mm wide or double column 183 mm wide, Helvetica/Arial.

**Architecture:** One R file per main figure (`fig_01_toe.R`, etc.). Each script reads canonical CSVs from `outputs/tables/`, builds 4 panels via ggplot2 + patchwork, exports PDF + PNG to `outputs/figures/main/`. A shared theme script defines NCC-compliant styling.

**Tech Stack:** ggplot2 (in tidyverse), patchwork, scales, viridisLite, ggtext (for sub/superscripts in axis labels).

**Spec covered:** Phase 3 of design spec.

**Working directory:** `/Users/christianmollmann/Documents/Papers/Gui/final_analyses/ncc_pipeline/`

**Depends on:** `phase-5-event-attribution-lock` git tag.

---

## Task 1: Add patchwork + ggtext to renv

```bash
R --no-save -e 'renv::install(c("patchwork", "ggtext"), prompt = FALSE); renv::snapshot(prompt = FALSE)'
git add renv.lock
git commit -m "chore: add patchwork + ggtext for figures"
```

---

## Task 2: Shared theme

**File:** `R/figures_theme.R`

```r
library(ggplot2)

ncc_theme <- function(base_size = 8) {
  theme_minimal(base_size = base_size, base_family = "Helvetica") +
    theme(
      panel.grid.minor = element_blank(),
      panel.grid.major = element_line(linewidth = 0.2, colour = "grey92"),
      axis.line = element_line(linewidth = 0.3, colour = "black"),
      axis.ticks = element_line(linewidth = 0.3, colour = "black"),
      axis.text = element_text(colour = "black"),
      strip.background = element_blank(),
      strip.text = element_text(face = "bold", hjust = 0),
      plot.title = element_text(face = "bold", hjust = 0, size = base_size + 1),
      plot.tag = element_text(face = "bold", size = base_size + 2),
      legend.position = "bottom",
      legend.key.size = unit(8, "pt"),
      plot.margin = margin(2, 4, 2, 2, "mm")
    )
}

SERIES_LABELS <- c(
  sd22_surface = "SD22 surface", sd22_bottom = "SD22 bottom",
  sd24_surface = "SD24 surface", sd24_bottom = "SD24 bottom"
)

SERIES_COLOURS <- c(
  sd22_surface = "#E69F00", sd22_bottom = "#D55E00",
  sd24_surface = "#56B4E9", sd24_bottom = "#0072B2"
)

SEASON_COLOURS <- c(DJF = "#1f77b4", MAM = "#2ca02c", JJA = "#d62728", SON = "#ff7f0e")

#' Save a ggplot at NCC spec (PDF + 600 dpi PNG, fixed dimensions in mm).
save_ncc_figure <- function(plot, basename, width_mm = 183, height_mm = 130) {
  for (ext in c("pdf", "png")) {
    out <- here::here("outputs", "figures", "main", paste0(basename, ".", ext))
    dir.create(dirname(out), recursive = TRUE, showWarnings = FALSE)
    ggplot2::ggsave(out, plot,
                     width = width_mm, height = height_mm, units = "mm",
                     dpi = 600, device = ext)
  }
  invisible(NULL)
}
```

---

## Task 3: Figure 1 — Time of Emergence

**File:** `R/fig_01_toe.R`

Panels: (a) ToE heatmap (series × season), (b) LOWESS signal + 2σ envelope for SD22 bottom JJA (representative), (c) SNR per series-season, (d) baseline-sensitivity comparison (3 baselines).

```r
library(tidyverse)
library(patchwork)
library(here)
source(here("R", "figures_theme.R"))

build_fig_01 <- function() {
  toe <- readr::read_csv(here("outputs", "tables", "toe_results_primary.csv"),
                          show_col_types = FALSE)
  toe_cons <- readr::read_csv(here("outputs", "tables", "toe_results_conservative.csv"),
                               show_col_types = FALSE) |> dplyr::mutate(baseline = "1950–1980")
  toe_wmo  <- readr::read_csv(here("outputs", "tables", "toe_results_wmo.csv"),
                               show_col_types = FALSE) |> dplyr::mutate(baseline = "1961–1990")
  toe_pri  <- toe |> dplyr::mutate(baseline = "1950–1985")
  seasonal <- readr::read_csv(here("outputs", "tables", "seasonal_means.csv"),
                               show_col_types = FALSE)

  # Panel a: ToE heatmap
  pa <- ggplot(toe_pri, aes(x = season, y = factor(series_id, levels = names(SERIES_LABELS)),
                              fill = toe_year)) +
    geom_tile(colour = "white", linewidth = 0.5) +
    geom_text(aes(label = ifelse(is.na(toe_year), "n.e.", as.character(toe_year))),
              size = 2.2, colour = "white", fontface = "bold") +
    scale_fill_viridis_c(option = "plasma", direction = -1, na.value = "grey70",
                         name = "Year of Emergence") +
    scale_y_discrete(labels = SERIES_LABELS) +
    labs(tag = "a", x = NULL, y = NULL) +
    ncc_theme()

  # Panel b: representative LOWESS time series (SD22 bottom JJA)
  rep <- seasonal |> dplyr::filter(series_id == "sd22_bottom", season == "JJA") |>
    dplyr::arrange(season_year)
  lo <- stats::lowess(rep$season_year, rep$mean_temp_c, f = 0.15)
  bs <- toe_pri |> dplyr::filter(series_id == "sd22_bottom", season == "JJA")
  threshold <- bs$baseline_mean + 2 * bs$baseline_sd

  pb <- ggplot(rep, aes(x = season_year)) +
    geom_point(aes(y = mean_temp_c), size = 0.6, colour = "grey60") +
    geom_line(data = data.frame(year = lo$x, signal = lo$y),
              aes(x = year, y = signal), colour = SERIES_COLOURS["sd22_bottom"], linewidth = 0.8) +
    geom_hline(yintercept = threshold, linetype = "dashed", colour = "darkred", linewidth = 0.4) +
    geom_vline(xintercept = bs$toe_year, colour = "darkred", linewidth = 0.4) +
    annotate("text", x = bs$toe_year + 1, y = threshold + 0.2,
             label = sprintf("ToE = %d", as.integer(bs$toe_year)),
             colour = "darkred", size = 2.5, hjust = 0) +
    labs(tag = "b", x = NULL, y = "JJA mean T (°C)",
         subtitle = "SD22 bottom — JJA") +
    ncc_theme()

  # Panel c: SNR bars
  pc <- toe_pri |>
    dplyr::mutate(series_label = SERIES_LABELS[series_id]) |>
    ggplot(aes(x = season, y = snr, fill = series_id)) +
    geom_col(position = position_dodge(width = 0.8), width = 0.7) +
    geom_hline(yintercept = 2, linetype = "dashed", colour = "grey40", linewidth = 0.3) +
    scale_fill_manual(values = SERIES_COLOURS, labels = SERIES_LABELS, name = NULL) +
    labs(tag = "c", x = NULL, y = "SNR (2015–2024)") +
    ncc_theme()

  # Panel d: baseline sensitivity
  combined <- dplyr::bind_rows(toe_pri, toe_cons, toe_wmo) |>
    dplyr::filter(!is.na(toe_year))
  pd <- ggplot(combined, aes(x = baseline, y = toe_year, colour = season)) +
    geom_jitter(width = 0.15, size = 1.2, alpha = 0.85) +
    scale_colour_manual(values = SEASON_COLOURS, name = NULL) +
    facet_wrap(~ factor(series_id, levels = names(SERIES_LABELS)),
               labeller = labeller(.default = function(x) SERIES_LABELS[x])) +
    labs(tag = "d", x = NULL, y = "ToE year") +
    ncc_theme() +
    theme(axis.text.x = element_text(angle = 30, hjust = 1))

  fig <- (pa + pb) / (pc + pd) + plot_layout(heights = c(1, 1.2))
  save_ncc_figure(fig, "fig_01_toe", width_mm = 183, height_mm = 160)
  fig
}
```

---

## Task 4: Figure 2 — Fingerprinting (DLM headline + counterfactual)

**File:** `R/fig_02_fingerprinting.R`

Panels: (a) DLM γ forest plot per series × driver (seasonal medians + range), (b) seasonal γ heatmap, (c) attributable MHW days time series (per-series), (d) annual obs vs counterfactual T for SD22 bottom.

```r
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

  # Panel a: forest plot — median γ per (series × driver) with min/max range
  pa <- dlm_summ |>
    dplyr::mutate(series_label = SERIES_LABELS[series_id]) |>
    ggplot(aes(x = gamma_median_seasons, y = series_label, colour = driver)) +
    geom_vline(xintercept = 0, linetype = "dashed", colour = "grey50", linewidth = 0.3) +
    geom_errorbarh(aes(xmin = gamma_min_seasons, xmax = gamma_max_seasons),
                   height = 0.2, position = position_dodge(width = 0.6)) +
    geom_point(size = 1.6, position = position_dodge(width = 0.6)) +
    scale_colour_brewer(palette = "Dark2") +
    labs(tag = "a", x = "DLM γ (median across seasons; range bars)", y = NULL,
         subtitle = "Seasonal DLM scaling factors") +
    ncc_theme()

  # Panel b: seasonal heatmap of γ (series × season × driver)
  pb <- dlm_seas |>
    dplyr::mutate(series_label = SERIES_LABELS[series_id]) |>
    ggplot(aes(x = season, y = factor(series_label, levels = SERIES_LABELS),
               fill = gamma)) +
    geom_tile(colour = "white", linewidth = 0.4) +
    scale_fill_gradient2(low = "#3b4cc0", mid = "white", high = "#b40426",
                          midpoint = 0, na.value = "grey80",
                          name = expression(gamma)) +
    facet_wrap(~ driver, nrow = 1) +
    labs(tag = "b", x = NULL, y = NULL) +
    ncc_theme()

  # Panel c: attributable MHW days per year per series
  pc <- cf |>
    dplyr::filter(year >= 1980) |>
    ggplot(aes(x = year, y = attributable_days, colour = series_id)) +
    geom_line(linewidth = 0.5, alpha = 0.85) +
    geom_smooth(method = "loess", span = 0.4, se = FALSE, linewidth = 0.7,
                show.legend = FALSE) +
    scale_colour_manual(values = SERIES_COLOURS, labels = SERIES_LABELS, name = NULL) +
    labs(tag = "c", x = NULL, y = "Attributable MHW days/yr",
         subtitle = "GMST + AMO removed via DLM γ") +
    ncc_theme()

  # Panel d: annual obs vs counterfactual (mean across series)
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
```

---

## Task 5: Figure 3 — MHW risk shift

**File:** `R/fig_03_mhw_risk.R`

Panels: (a) PR per series with bootstrap CI, (b) MHW count pre vs post-ToE, (c) duration distribution pre vs post (violin), (d) GEV return-level curves per series.

```r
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

  # Panel a: probabilistic PR with CI
  pa <- prob |>
    dplyr::mutate(series_label = SERIES_LABELS[series_id]) |>
    ggplot(aes(x = pr, y = series_label, colour = series_id)) +
    geom_vline(xintercept = 1, linetype = "dashed", colour = "grey50", linewidth = 0.3) +
    geom_errorbarh(aes(xmin = pr_ci_lower, xmax = pr_ci_upper), height = 0.2) +
    geom_point(size = 2) +
    scale_colour_manual(values = SERIES_COLOURS, guide = "none") +
    labs(tag = "a", x = "Probability ratio (PR) — current/reference exceedance of baseline 90th%",
         y = NULL, subtitle = "1950–1970 vs 2010–2024") +
    ncc_theme()

  # Panel b: pre/post-ToE event counts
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

  # Panel c: duration distribution pre vs post-ToE (using ToE per series)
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

  # Panel d: GEV return level curves
  pd <- rl |>
    dplyr::mutate(series_label = SERIES_LABELS[series_id]) |>
    ggplot(aes(x = return_period, y = return_level, colour = season)) +
    geom_line(linewidth = 0.6) +
    geom_point(size = 1.2) +
    scale_x_log10() +
    scale_colour_manual(values = SEASON_COLOURS, name = NULL) +
    facet_wrap(~ factor(series_label, levels = SERIES_LABELS), nrow = 1) +
    labs(tag = "d", x = "Return period (years, log)",
         y = "Return level (°C anomaly)") +
    ncc_theme()

  fig <- (pa / pb / pc) | pd
  fig <- fig + plot_layout(widths = c(1, 1.2))
  save_ncc_figure(fig, "fig_03_mhw_risk", width_mm = 183, height_mm = 200)
  fig
}
```

---

## Task 6: Figure 4 — Event attribution

**File:** `R/fig_04_event_attribution.R`

Panels: (a) E2 time series + GAM trend + de-forced for SD22 bottom, (b) PR vs threshold (all 4 series), (c) FAR vs threshold, (d) headline lollipop (per-series PR + FAR at E2=150).

```r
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

  # Panel a: SD22 bottom E2 series
  rep <- defrc |> dplyr::filter(series_id == "sd22_bottom")
  pa <- ggplot(rep, aes(x = year)) +
    geom_col(aes(y = e2_cdays), fill = "grey80") +
    geom_line(aes(y = fitted_trend), colour = "#d62728", linewidth = 0.8) +
    geom_line(aes(y = e2_deforced), colour = "#2ca02c", linewidth = 0.5,
              linetype = "dashed") +
    annotate("text", x = 1955, y = max(rep$e2_cdays, na.rm = TRUE),
             label = "GAM trend (red)\nde-forced (green)", hjust = 0, size = 2.3) +
    labs(tag = "a", x = NULL, y = "Cumulative MHW intensity (°C·days)",
         subtitle = "SD22 bottom") +
    ncc_theme()

  # Panel b: PR vs threshold
  pb <- grid |>
    dplyr::mutate(series_label = SERIES_LABELS[series_id]) |>
    ggplot(aes(x = threshold, y = pr, colour = series_id, fill = series_id)) +
    geom_ribbon(aes(ymin = pr_ci_lower, ymax = pr_ci_upper),
                alpha = 0.15, colour = NA) +
    geom_line(linewidth = 0.6) +
    geom_hline(yintercept = 1, linetype = "dashed", colour = "grey50", linewidth = 0.3) +
    scale_colour_manual(values = SERIES_COLOURS, labels = SERIES_LABELS, name = NULL) +
    scale_fill_manual(values = SERIES_COLOURS, guide = "none") +
    labs(tag = "b", x = "E2 threshold (°C·days)", y = "PR") +
    ncc_theme()

  # Panel c: FAR vs threshold
  pc <- grid |>
    dplyr::mutate(series_label = SERIES_LABELS[series_id]) |>
    ggplot(aes(x = threshold, y = far, colour = series_id, fill = series_id)) +
    geom_ribbon(aes(ymin = far_ci_lower, ymax = far_ci_upper),
                alpha = 0.15, colour = NA) +
    geom_line(linewidth = 0.6) +
    scale_colour_manual(values = SERIES_COLOURS, labels = SERIES_LABELS, guide = "none") +
    scale_fill_manual(values = SERIES_COLOURS, guide = "none") +
    labs(tag = "c", x = "E2 threshold (°C·days)", y = "FAR") +
    ncc_theme()

  # Panel d: headline lollipop
  pd <- main |>
    dplyr::mutate(series_label = SERIES_LABELS[series_id]) |>
    ggplot(aes(x = pr, y = factor(series_label, levels = SERIES_LABELS), colour = series_id)) +
    geom_segment(aes(x = 1, xend = pr, yend = series_label), linewidth = 0.5) +
    geom_point(size = 2) +
    geom_text(aes(label = sprintf("FAR=%.2f", far)),
              hjust = -0.2, size = 2.4, vjust = -0.5) +
    scale_colour_manual(values = SERIES_COLOURS, guide = "none") +
    labs(tag = "d", x = "PR at E2 = 150 °C·days", y = NULL) +
    ncc_theme()

  fig <- (pa + pb) / (pc + pd)
  save_ncc_figure(fig, "fig_04_event_attribution", width_mm = 183, height_mm = 150)
  fig
}
```

---

## Task 7: Figure 5 — Record-shattering

**File:** `R/fig_05_record_shattering.R`

Panels: (a) classification tile plot (series × season × year, coloured by class), (b) non-stationary GEV slope per series-season, (c) annual max anomaly + 1000-yr threshold (representative SD22 bottom JJA), (d) shattering-count summary.

```r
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

  # Panel a: classification tile plot
  pa <- ggplot(cls, aes(x = season_year, y = season,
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

  # Panel b: non-stationary slope μ_1 per series-season
  ns <- ns |> dplyr::mutate(series_label = SERIES_LABELS[series_id],
                              significant = .data$p_lrt < 0.05)
  pb <- ggplot(ns, aes(x = season, y = mu_slope,
                         fill = significant,
                         colour = factor(series_label, levels = SERIES_LABELS))) +
    geom_hline(yintercept = 0, linetype = "dashed", colour = "grey50", linewidth = 0.3) +
    geom_col(position = position_dodge(width = 0.7), width = 0.6, colour = NA) +
    scale_fill_manual(values = c(`TRUE` = "#d62728", `FALSE` = "grey80"),
                       labels = c(`TRUE` = "p<0.05", `FALSE` = "n.s."), name = NULL) +
    scale_colour_manual(values = SERIES_COLOURS, name = NULL) +
    facet_wrap(~ factor(series_label, levels = SERIES_LABELS), nrow = 1) +
    labs(tag = "b", x = NULL, y = "Non-stationary GEV μ slope (°C/yr)") +
    ncc_theme() +
    theme(axis.text.x = element_text(angle = 25, hjust = 1))

  # Panel c: representative SD22 bottom JJA annual max + non-stat 1000-yr threshold
  rep <- cls |> dplyr::filter(series_id == "sd22_bottom", season == "JJA") |>
    dplyr::arrange(season_year)
  pc <- ggplot(rep, aes(x = season_year, y = annual_max_anom)) +
    geom_line(colour = "grey60", linewidth = 0.4) +
    geom_point(aes(colour = classification), size = 1.4) +
    geom_line(aes(y = rl_1000_ns), colour = "#b30000", linetype = "dashed", linewidth = 0.5) +
    scale_colour_manual(
      values = c(normal = "grey60", elevated = "#fee08b",
                  record_breaking = "#fc8d59", record_shattering = "#b30000"),
      name = NULL
    ) +
    labs(tag = "c", x = NULL, y = "Annual max anom. (°C)",
         subtitle = "SD22 bottom JJA — non-stat 1000-yr threshold dashed") +
    ncc_theme()

  # Panel d: shattering count by series-season
  pd <- cls |>
    dplyr::filter(is_shattering) |>
    dplyr::count(series_id, season) |>
    dplyr::mutate(series_label = SERIES_LABELS[series_id]) |>
    ggplot(aes(x = season, y = factor(series_label, levels = SERIES_LABELS), fill = n)) +
    geom_tile(colour = "white", linewidth = 0.5) +
    geom_text(aes(label = n), colour = "white", fontface = "bold", size = 2.4) +
    scale_fill_gradient(low = "#fdd49e", high = "#b30000", name = "N", na.value = "grey90") +
    labs(tag = "d", x = NULL, y = NULL) +
    ncc_theme()

  fig <- (pa | (pb / pc / pd)) + plot_layout(widths = c(1.4, 1))
  save_ncc_figure(fig, "fig_05_record_shattering", width_mm = 183, height_mm = 220)
  fig
}
```

---

## Task 8: Wire figures into `_targets.R`, render, commit, tag

```r
# In tar_option_set packages, add: "patchwork", "scales"

# In source block, add:
source("R/figures_theme.R")
source("R/fig_01_toe.R")
source("R/fig_02_fingerprinting.R")
source("R/fig_03_mhw_risk.R")
source("R/fig_04_event_attribution.R")
source("R/fig_05_record_shattering.R")

# Append targets:
tar_target(figure_01, build_fig_01()),
tar_target(figure_02, build_fig_02()),
tar_target(figure_03, build_fig_03()),
tar_target(figure_04, build_fig_04()),
tar_target(figure_05, build_fig_05()),
```

Run, commit, tag.

```bash
R --no-save -e 'targets::tar_make()'
git add R/figures_theme.R R/fig_*.R _targets.R outputs/figures/main/
git commit -m "feat: build 5 NCC main figures from locked numbers"
git tag -a phase-6-figures-lock -m "All 5 main figures rendered at NCC spec (PDF + 600 dpi PNG)"
```

---

## Exit gate

- [ ] `tar_make()` runs cleanly
- [ ] `outputs/figures/main/fig_0{1,2,3,4,5}_*.{pdf,png}` all exist
- [ ] Visual sanity check: open PDFs and confirm 4 panels per figure, no overlapping text, axis labels present
- [ ] `git tag` shows `phase-6-figures-lock`
