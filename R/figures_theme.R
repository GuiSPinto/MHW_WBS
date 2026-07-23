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

# Canonical meteorological season order for all axes, facets and legends.
SEASON_LEVELS <- c("DJF", "MAM", "JJA", "SON")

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
