library(tidyverse)
library(changepoint)
library(strucchange)

#' Detect changepoints in a single seasonal-mean time series.
detect_changepoints <- function(years, values, method = c("pelt", "bai_perron"),
                                min_segment_length = 5L) {
  method <- match.arg(method)
  ord <- order(years)
  years <- years[ord]
  values <- values[ord]

  if (method == "pelt") {
    cpt <- changepoint::cpt.meanvar(
      values,
      method = "PELT",
      penalty = "MBIC",
      minseglen = min_segment_length
    )
    cp_idx <- changepoint::cpts(cpt)
    cp_years <- if (length(cp_idx) > 0) years[cp_idx] else integer(0)
  } else {
    bp <- strucchange::breakpoints(values ~ 1, h = min_segment_length / length(values))
    cp_idx <- bp$breakpoints
    cp_idx <- cp_idx[!is.na(cp_idx)]
    cp_years <- if (length(cp_idx) > 0) years[cp_idx] else integer(0)
  }

  if (length(cp_years) == 0L) {
    return(tibble::tibble(method = method, cp_year = integer(0), n_cps = 0L))
  }
  tibble::tibble(method = method, cp_year = as.integer(cp_years), n_cps = length(cp_years))
}

#' Run changepoint detection for every series × season × method combination.
detect_changepoints_all <- function(seasonal_table, min_segment_length = 5L) {
  seasonal_table %>%
    dplyr::group_by(.data$series_id, .data$season) %>%
    dplyr::group_modify(function(.x, .y) {
      dplyr::bind_rows(
        detect_changepoints(.x$season_year, .x$mean_temp_c, "pelt", min_segment_length),
        detect_changepoints(.x$season_year, .x$mean_temp_c, "bai_perron", min_segment_length)
      )
    }) %>%
    dplyr::ungroup()
}

#' Compute consensus changepoint year per series-season.
#' "Consensus" = changepoint year reported by both methods within ±agreement_window years.
consensus_changepoints <- function(cp_table, agreement_window = 2L) {
  by_grp <- split(cp_table, list(cp_table$series_id, cp_table$season), drop = TRUE)
  out <- purrr::map_dfr(by_grp, function(g) {
    pelt <- g$cp_year[g$method == "pelt"]
    bp   <- g$cp_year[g$method == "bai_perron"]
    matches <- integer(0)
    for (p in pelt) {
      hits <- bp[abs(bp - p) <= agreement_window]
      if (length(hits) > 0) matches <- c(matches, round((p + mean(hits)) / 2))
    }
    tibble::tibble(
      series_id = unique(g$series_id),
      season = unique(g$season),
      consensus_cp_years = list(sort(unique(matches)))
    )
  })
  out
}

write_changepoint_outputs <- function(cp_all, consensus, summary_path, consensus_path) {
  dir.create(dirname(summary_path), recursive = TRUE, showWarnings = FALSE)
  readr::write_csv(cp_all, summary_path)
  consensus %>%
    dplyr::mutate(consensus_cp_years = sapply(.data$consensus_cp_years,
                                              function(x) paste(x, collapse = ","))) %>%
    readr::write_csv(consensus_path)
  list(summary = summary_path, consensus = consensus_path)
}
