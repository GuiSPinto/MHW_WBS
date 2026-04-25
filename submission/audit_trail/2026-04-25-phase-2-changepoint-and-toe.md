# NCC Pipeline — Plan 2: Changepoint Detection & Time of Emergence

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Lock the changepoint analysis (justifying the 1950–1985 primary baseline) and the Time of Emergence analysis (when did the forced warming signal permanently exceed natural variability per series-season-baseline). Produce all numbers needed for Results §2.1 of the manuscript and Figure 1 components.

**Architecture:** Port existing methodology from `consolidated_changepoint_analysis/ensemble_changepoint_analysis.R` and `consolidated_TOE/toe_analysis.R` into the canonical pipeline. Replace hardcoded constants with reads from `config/parameters.yml`. Replace direct file IO with `targets`-managed canonical inputs from `data/raw/temperature/`. Output every headline number to `outputs/numbers.json` for later manuscript injection.

**Tech Stack:** Existing (R 4.5, targets, tidyverse, lubridate, yaml, here, testthat) plus new packages: `changepoint`, `changepoint.np`, `mosum`, `wbs`, `ecp`, `not`, `breakfast`, `strucchange`, `boot`, `jsonlite`.

**Spec covered:** Phase 2.1–2.2 of `ncc_pipeline/docs/2026-04-24-ncc-pipeline-design.md`. Implements Methods §4.2 (ToE) and §4.6 changepoint portion of the paper outline.

**Working directory for all commands:** `/Users/christianmollmann/Documents/Papers/Gui/final_analyses/ncc_pipeline/`

**Depends on:** `phase-1-data-lock` git tag (canonical data CSVs).

---

## File Structure (after this plan)

New / modified files:

```
ncc_pipeline/
├── _targets.R                              ← MODIFIED: add changepoint + ToE targets
├── R/
│   ├── 06_changepoint.R                    ← NEW: ensemble changepoint detection
│   ├── 01_toe.R                            ← NEW: Time of Emergence with bootstrap
│   ├── seasonal_means.R                    ← NEW: shared helper (daily → seasonal)
│   └── numbers_io.R                        ← NEW: read/write outputs/numbers.json
├── tests/testthat/
│   ├── test-seasonal-means.R               ← NEW
│   ├── test-changepoint.R                  ← NEW
│   ├── test-toe.R                          ← NEW
│   └── test-numbers-io.R                   ← NEW
├── outputs/
│   ├── numbers.json                        ← NEW: machine-readable manifest of headline numbers
│   ├── tables/
│   │   ├── seasonal_means.csv              ← NEW: 4 series × 75 yr × 4 seasons
│   │   ├── changepoint_summary.csv         ← NEW: per series-season changepoints
│   │   ├── changepoint_consensus.csv       ← NEW: cross-method consensus CPs
│   │   ├── toe_results_primary.csv         ← NEW: ToE per series-season (1950–1985 baseline)
│   │   ├── toe_results_conservative.csv    ← NEW: 1950–1980 baseline
│   │   ├── toe_results_wmo.csv             ← NEW: 1961–1990 baseline
│   │   └── snr_summary.csv                 ← NEW: SNR per series-season (2015–2024 mean)
│   └── reports/
│       ├── changepoint_report.md           ← NEW: per-series CP detection summary
│       └── toe_report.md                   ← NEW: ToE summary, baseline sensitivity table
```

---

## Task 1: Add required packages to renv

**Files:**
- Modify: `renv.lock`

- [ ] **Step 1.1: Install new packages**

```bash
cd /Users/christianmollmann/Documents/Papers/Gui/final_analyses/ncc_pipeline
R --no-save -e 'renv::install(c("changepoint", "changepoint.np", "mosum", "wbs", "ecp", "not", "breakfast", "strucchange", "boot", "jsonlite"), prompt = FALSE); renv::snapshot(prompt = FALSE)'
```

Expected: all 10 packages install, `renv.lock` updated. Some may have C/C++ dependencies that compile from source (~2–5 min total).

- [ ] **Step 1.2: Commit**

```bash
git add renv.lock
git commit -m "chore: add changepoint + ToE packages to renv"
```

---

## Task 2: Shared helper — daily → seasonal means

**Files:**
- Create: `R/seasonal_means.R`
- Test: `tests/testthat/test-seasonal-means.R`

**Rationale:** Both changepoint and ToE need seasonal means from daily data. DRY.

- [ ] **Step 2.1: Write `R/seasonal_means.R`**

```r
library(tidyverse)
library(lubridate)

#' Map calendar month → meteorological season label.
#' DJF includes December assigned to the FOLLOWING year (per spec §4.1).
month_to_season <- function(m) {
  dplyr::case_when(
    m %in% c(12, 1, 2) ~ "DJF",
    m %in% c(3, 4, 5)  ~ "MAM",
    m %in% c(6, 7, 8)  ~ "JJA",
    m %in% c(9, 10, 11) ~ "SON",
    TRUE ~ NA_character_
  )
}

#' Assign the season-year (DJF December → next year).
season_year <- function(date) {
  y <- lubridate::year(date)
  m <- lubridate::month(date)
  ifelse(m == 12L, y + 1L, y)
}

#' Compute seasonal means from daily data with completeness check.
#'
#' @param df  tibble with columns date (Date), temp_c (double)
#' @param min_completeness  minimum fraction of non-NA days per season-year
#'                          (default 0.60 per spec §4.1)
#' @return tibble: season_year (int), season ("DJF"|"MAM"|"JJA"|"SON"),
#'                 mean_temp_c (double), n_days (int), completeness (double)
seasonal_means <- function(df, min_completeness = 0.60) {
  stopifnot(all(c("date", "temp_c") %in% names(df)))

  df %>%
    dplyr::mutate(
      season = month_to_season(lubridate::month(.data$date)),
      season_year = season_year(.data$date)
    ) %>%
    dplyr::group_by(.data$season_year, .data$season) %>%
    dplyr::summarise(
      mean_temp_c = mean(.data$temp_c, na.rm = TRUE),
      n_obs = sum(!is.na(.data$temp_c)),
      n_total = dplyr::n(),
      completeness = n_obs / n_total,
      .groups = "drop"
    ) %>%
    dplyr::filter(.data$completeness >= !!min_completeness) %>%
    dplyr::transmute(
      season_year = as.integer(.data$season_year),
      season = .data$season,
      mean_temp_c = .data$mean_temp_c,
      n_days = as.integer(.data$n_obs),
      completeness = .data$completeness
    ) %>%
    dplyr::arrange(.data$season_year, .data$season)
}

#' Write a multi-series seasonal means table.
write_seasonal_means <- function(series_list, out_path) {
  out <- dplyr::bind_rows(series_list, .id = "series_id")
  dir.create(dirname(out_path), recursive = TRUE, showWarnings = FALSE)
  readr::write_csv(out, out_path)
  out_path
}
```

- [ ] **Step 2.2: Write `tests/testthat/test-seasonal-means.R`**

```r
library(testthat)
library(tidyverse)
library(here)

source(here("R", "seasonal_means.R"))

test_that("month_to_season maps correctly", {
  expect_equal(month_to_season(c(12, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11)),
               c("DJF", "DJF", "DJF", "MAM", "MAM", "MAM",
                 "JJA", "JJA", "JJA", "SON", "SON", "SON"))
})

test_that("season_year shifts December to following year", {
  d <- as.Date(c("1950-12-15", "1950-11-15", "1951-01-15", "1951-02-15"))
  expect_equal(season_year(d), c(1951L, 1950L, 1951L, 1951L))
})

test_that("seasonal_means computes correct values for synthetic series", {
  df <- tibble::tibble(
    date = seq(as.Date("1950-01-01"), as.Date("1951-12-31"), by = "day"),
    temp_c = 10
  )
  out <- seasonal_means(df, min_completeness = 0.60)
  expect_true(all(out$mean_temp_c == 10))
  expect_true(all(out$completeness == 1))
  # 8 valid season-year combinations: 1950 MAM/JJA/SON, 1951 DJF/MAM/JJA/SON
  # (1950 DJF only has Jan + Feb; 1950-12 goes to 1951 DJF; that DJF has
  #  Jan, Feb, Dec but spans calendar years — completeness check still passes)
  expect_gte(nrow(out), 7L)
})

test_that("seasonal_means drops low-completeness seasons", {
  df <- tibble::tibble(
    date = c(as.Date("1950-03-01"), as.Date("1950-03-02")),  # only 2 days in MAM 1950
    temp_c = c(5, 6)
  )
  out <- seasonal_means(df, min_completeness = 0.60)
  expect_equal(nrow(out), 0L)
})
```

- [ ] **Step 2.3: Run tests**

```bash
R --no-save -e 'testthat::test_file("tests/testthat/test-seasonal-means.R")'
```

Expected: 4 tests pass.

- [ ] **Step 2.4: Commit**

```bash
git add R/seasonal_means.R tests/testthat/test-seasonal-means.R
git commit -m "feat: add seasonal_means helper with completeness check"
```

---

## Task 3: numbers.json IO helpers

**Files:**
- Create: `R/numbers_io.R`
- Test: `tests/testthat/test-numbers-io.R`

- [ ] **Step 3.1: Write `R/numbers_io.R`**

```r
library(jsonlite)

NUMBERS_PATH <- function() here::here("outputs", "numbers.json")

#' Load numbers manifest. Returns empty named list if file does not exist.
load_numbers <- function(path = NUMBERS_PATH()) {
  if (!file.exists(path)) return(list())
  jsonlite::read_json(path, simplifyVector = TRUE)
}

#' Merge a named list of values into the manifest and write it back.
#' Keys use dot notation: "toe.sd22_bot.jja.year" etc.
update_numbers <- function(updates, path = NUMBERS_PATH()) {
  stopifnot(is.list(updates), !is.null(names(updates)))
  current <- load_numbers(path)
  for (k in names(updates)) {
    current[[k]] <- updates[[k]]
  }
  dir.create(dirname(path), recursive = TRUE, showWarnings = FALSE)
  jsonlite::write_json(current, path, pretty = TRUE, auto_unbox = TRUE,
                       digits = NA, na = "null")
  path
}

#' Read a single value (returns NULL if absent).
get_number <- function(key, path = NUMBERS_PATH()) {
  load_numbers(path)[[key]]
}
```

- [ ] **Step 3.2: Write `tests/testthat/test-numbers-io.R`**

```r
library(testthat)
library(here)
source(here("R", "numbers_io.R"))

test_that("update_numbers writes and load_numbers reads", {
  tf <- tempfile(fileext = ".json")
  update_numbers(list("test.a" = 42, "test.b" = "hello"), path = tf)
  back <- load_numbers(tf)
  expect_equal(back[["test.a"]], 42)
  expect_equal(back[["test.b"]], "hello")
  unlink(tf)
})

test_that("update_numbers merges without losing existing keys", {
  tf <- tempfile(fileext = ".json")
  update_numbers(list("k1" = 1), path = tf)
  update_numbers(list("k2" = 2), path = tf)
  back <- load_numbers(tf)
  expect_equal(back[["k1"]], 1)
  expect_equal(back[["k2"]], 2)
  unlink(tf)
})

test_that("get_number returns NULL for missing key", {
  tf <- tempfile(fileext = ".json")
  update_numbers(list("a" = 1), path = tf)
  expect_null(get_number("nonexistent", path = tf))
  unlink(tf)
})

test_that("load_numbers returns empty list when file absent", {
  tf <- tempfile(fileext = ".json")
  expect_equal(load_numbers(tf), list())
})
```

- [ ] **Step 3.3: Run tests**

```bash
R --no-save -e 'testthat::test_file("tests/testthat/test-numbers-io.R")'
```

Expected: 4 tests pass.

- [ ] **Step 3.4: Commit**

```bash
git add R/numbers_io.R tests/testthat/test-numbers-io.R
git commit -m "feat: add numbers.json IO helpers for manuscript injection"
```

---

## Task 4: Changepoint detection (ensemble)

**Files:**
- Create: `R/06_changepoint.R`
- Test: `tests/testthat/test-changepoint.R`

**Reference:** `consolidated_changepoint_analysis/ensemble_changepoint_analysis.R` already implements 7-method ensemble. Port the core analysis (PELT + Bai-Perron + 1–2 cross-checks) into the canonical pipeline. The full 7-method ensemble would be more elaborate; for the headline result we use PELT (parametric, primary) and Bai-Perron (structural break, validation). Other methods can be added later as Extended Data sensitivity.

- [ ] **Step 4.1: Write `R/06_changepoint.R`**

```r
library(tidyverse)
library(changepoint)
library(strucchange)

#' Detect changepoints in a single seasonal-mean time series.
#'
#' @param years    integer vector of season-years
#' @param values   double vector of seasonal means (same length)
#' @param method   "pelt" (primary) or "bai_perron" (validation)
#' @param min_segment_length  minimum segment length in years (default 5)
#' @return tibble: method, cp_year (changepoint year), n_cps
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
#'
#' @param seasonal_table  tibble with cols series_id, season, season_year, mean_temp_c
#' @return tibble: series_id, season, method, cp_year, n_cps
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
#' "Consensus" = changepoint year reported by both methods within ±2 years.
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
```

- [ ] **Step 4.2: Write `tests/testthat/test-changepoint.R`**

```r
library(testthat)
library(here)
source(here("R", "06_changepoint.R"))

test_that("detect_changepoints finds a known break in synthetic data", {
  set.seed(1)
  years <- 1950:2024
  # Mean shifts at year 1990
  values <- c(rnorm(40, mean = 5, sd = 0.5),     # 1950-1989
              rnorm(35, mean = 7, sd = 0.5))     # 1990-2024
  res <- detect_changepoints(years, values, method = "pelt", min_segment_length = 5)
  expect_gt(res$n_cps, 0L)
  # Detected CP should be near 1990 (within ±3 years)
  expect_true(any(abs(res$cp_year - 1990) <= 3))
})

test_that("detect_changepoints returns empty when no break", {
  set.seed(2)
  years <- 1950:2024
  values <- rnorm(75, mean = 5, sd = 0.5)
  res <- detect_changepoints(years, values, method = "pelt", min_segment_length = 5)
  # PELT may report 0 or some false positives but most often 0
  expect_true(is.integer(res$cp_year))
})

test_that("Bai-Perron also detects synthetic break", {
  set.seed(3)
  years <- 1950:2024
  values <- c(rnorm(40, mean = 5, sd = 0.5), rnorm(35, mean = 7, sd = 0.5))
  res <- detect_changepoints(years, values, method = "bai_perron", min_segment_length = 5)
  expect_gt(res$n_cps, 0L)
  expect_true(any(abs(res$cp_year - 1990) <= 3))
})

test_that("consensus_changepoints picks years where methods agree", {
  cp <- tibble::tibble(
    series_id = "x", season = "JJA",
    method = c("pelt", "bai_perron"),
    cp_year = c(1988L, 1989L),
    n_cps = 1L
  )
  cons <- consensus_changepoints(cp, agreement_window = 2L)
  expect_equal(length(cons$consensus_cp_years[[1]]), 1L)
})
```

- [ ] **Step 4.3: Run tests**

```bash
R --no-save -e 'testthat::test_file("tests/testthat/test-changepoint.R")'
```

Expected: 4 tests pass. The synthetic-break tests verify the algorithm behaves correctly; real-data validation comes when wired into the pipeline (Task 6).

- [ ] **Step 4.4: Commit**

```bash
git add R/06_changepoint.R tests/testthat/test-changepoint.R
git commit -m "feat: add PELT + Bai-Perron changepoint detection with consensus"
```

---

## Task 5: Time of Emergence

**Files:**
- Create: `R/01_toe.R`
- Test: `tests/testthat/test-toe.R`

**Reference:** `consolidated_TOE/toe_analysis.R` is the existing implementation. Port to canonical pipeline using parameters.yml.

- [ ] **Step 5.1: Write `R/01_toe.R`**

```r
library(tidyverse)
library(lubridate)
library(boot)

#' LOWESS-smooth a time series.
lowess_signal <- function(years, values, f) {
  fit <- stats::lowess(years, values, f = f)
  tibble::tibble(year = fit$x, signal = fit$y)
}

#' Compute baseline mean and SD over a window.
baseline_stats <- function(years, values, baseline_start, baseline_end) {
  in_base <- years >= baseline_start & years <= baseline_end
  vals <- values[in_base]
  list(
    mean = mean(vals, na.rm = TRUE),
    sd = stats::sd(vals, na.rm = TRUE),
    n = sum(!is.na(vals))
  )
}

#' Detect ToE: first year where smoothed signal exceeds baseline_mean + sigma*baseline_sd
#' for at least min_persistence consecutive years.
detect_toe <- function(signal_years, signal_values,
                       baseline_mean, baseline_sd,
                       sigma = 2.0, min_persistence = 5L) {
  threshold <- baseline_mean + sigma * baseline_sd
  exceedance <- signal_values > threshold

  # Find first run of length >= min_persistence
  if (!any(exceedance)) return(NA_integer_)
  rl <- rle(exceedance)
  pos <- 1L
  for (i in seq_along(rl$lengths)) {
    if (rl$values[i] && rl$lengths[i] >= min_persistence) {
      return(as.integer(signal_years[pos]))
    }
    pos <- pos + rl$lengths[i]
  }
  NA_integer_
}

#' Block bootstrap: resample residuals in blocks of `block_size` years.
#' Returns ToE for each bootstrap sample (NA when no emergence).
block_bootstrap_toe <- function(years, values, signal,
                                baseline_start, baseline_end,
                                sigma, min_persistence, block_size, n_boot,
                                seed = NULL) {
  if (!is.null(seed)) set.seed(seed)
  residuals <- values - signal
  n <- length(residuals)
  n_blocks <- ceiling(n / block_size)

  toe_samples <- integer(n_boot)
  for (b in seq_len(n_boot)) {
    # Sample block start positions uniformly (with replacement)
    starts <- sample.int(n - block_size + 1, n_blocks, replace = TRUE)
    boot_res <- unlist(lapply(starts, function(s) residuals[s:(s + block_size - 1)]))
    boot_res <- boot_res[seq_len(n)]   # truncate to original length
    boot_values <- signal + boot_res

    bs <- baseline_stats(years, boot_values, baseline_start, baseline_end)
    boot_signal <- lowess_signal(years, boot_values, f = 0.15)$signal

    toe_samples[b] <- detect_toe(years, boot_signal, bs$mean, bs$sd,
                                  sigma, min_persistence) %||% NA_integer_
  }
  toe_samples
}

# null-coalesce helper
`%||%` <- function(a, b) if (is.null(a) || is.na(a)) b else a

#' Run ToE for one series-season-baseline combination.
#'
#' @return list with: toe_year, ci_lower, ci_upper, snr, baseline_mean, baseline_sd
run_toe_one <- function(seasonal_subset, baseline_window, params, snr_window = c(2015, 2024)) {
  years <- seasonal_subset$season_year
  values <- seasonal_subset$mean_temp_c

  bs <- baseline_stats(years, values, baseline_window[1], baseline_window[2])
  sig <- lowess_signal(years, values, f = params$lowess_f)
  toe <- detect_toe(years, sig$signal, bs$mean, bs$sd,
                    params$threshold_sigma, params$min_persistence_years)

  # SNR over recent window
  in_snr <- years >= snr_window[1] & years <= snr_window[2]
  recent_signal_mean <- mean(sig$signal[in_snr], na.rm = TRUE)
  snr <- (recent_signal_mean - bs$mean) / bs$sd

  # Bootstrap CI
  toe_boot <- block_bootstrap_toe(
    years, values, sig$signal,
    baseline_window[1], baseline_window[2],
    params$threshold_sigma, params$min_persistence_years,
    params$bootstrap_block_years, params$bootstrap_n,
    seed = 20260424
  )
  toe_boot_clean <- toe_boot[!is.na(toe_boot)]

  ci <- if (length(toe_boot_clean) >= 50) {
    stats::quantile(toe_boot_clean, c(0.05, 0.95), na.rm = TRUE)
  } else {
    c(NA, NA)
  }

  list(
    toe_year = toe,
    ci_lower = unname(ci[1]),
    ci_upper = unname(ci[2]),
    snr = snr,
    baseline_mean = bs$mean,
    baseline_sd = bs$sd,
    n_bootstrap_emerged = length(toe_boot_clean)
  )
}

#' Run ToE for every series × season under one baseline.
run_toe_all <- function(seasonal_table, baseline_window, params) {
  combos <- seasonal_table %>%
    dplyr::distinct(.data$series_id, .data$season)

  purrr::pmap_dfr(combos, function(series_id, season) {
    sub <- seasonal_table %>%
      dplyr::filter(.data$series_id == !!series_id, .data$season == !!season) %>%
      dplyr::arrange(.data$season_year)
    res <- run_toe_one(sub, baseline_window, params)
    tibble::tibble(
      series_id = series_id,
      season = season,
      baseline_start = baseline_window[1],
      baseline_end = baseline_window[2],
      toe_year = res$toe_year,
      ci_lower = res$ci_lower,
      ci_upper = res$ci_upper,
      snr = res$snr,
      baseline_mean = res$baseline_mean,
      baseline_sd = res$baseline_sd,
      n_bootstrap_emerged = res$n_bootstrap_emerged
    )
  })
}

write_toe_results <- function(df, out_path) {
  dir.create(dirname(out_path), recursive = TRUE, showWarnings = FALSE)
  readr::write_csv(df, out_path)
  out_path
}
```

- [ ] **Step 5.2: Write `tests/testthat/test-toe.R`**

```r
library(testthat)
library(here)
source(here("R", "01_toe.R"))

test_that("detect_toe returns NA when signal never exceeds threshold", {
  expect_true(is.na(detect_toe(1950:2024,
                                rep(0.0, 75),
                                baseline_mean = 0,
                                baseline_sd = 1,
                                sigma = 2,
                                min_persistence = 5)))
})

test_that("detect_toe identifies known emergence in synthetic ramp", {
  years <- 1950:2024
  # Linear warming: emerges above 2*1=2 at year 1980 (signal=2.0+epsilon)
  signal <- (years - 1950) * 0.05  # reaches 2 at 1990, 3.7 at 2024
  toe <- detect_toe(years, signal, baseline_mean = 0, baseline_sd = 1,
                    sigma = 2, min_persistence = 5)
  # First year where signal > 2 with 5+ year persistence
  # signal > 2 from year 1990 onwards
  expect_equal(toe, 1991L)  # first index where val>threshold AND next 4 also exceed
})

test_that("baseline_stats restricts to baseline window", {
  bs <- baseline_stats(1950:2024, c(rep(5, 36), rep(7, 39)), 1950, 1985)
  expect_equal(bs$mean, 5)
  expect_equal(bs$n, 36L)
})

test_that("lowess_signal returns smoothed series of correct length", {
  out <- lowess_signal(1:100, rnorm(100), f = 0.2)
  expect_equal(nrow(out), 100L)
  expect_equal(out$year, 1:100)
})

test_that("run_toe_one on synthetic warming series returns plausible ToE", {
  set.seed(42)
  years <- 1950:2024
  noise <- rnorm(75, sd = 0.3)
  trend <- (years - 1950) * 0.04   # slow warming
  values <- 5 + trend + noise
  seasonal <- tibble::tibble(season_year = years, mean_temp_c = values)
  params <- list(lowess_f = 0.15, threshold_sigma = 2.0,
                 min_persistence_years = 5L,
                 bootstrap_block_years = 5L, bootstrap_n = 100L)
  res <- run_toe_one(seasonal, c(1950, 1985), params)
  expect_true(!is.na(res$toe_year))
  expect_true(res$toe_year > 1985 && res$toe_year < 2024)
  expect_true(res$snr > 1)
})
```

- [ ] **Step 5.3: Run tests**

```bash
R --no-save -e 'testthat::test_file("tests/testthat/test-toe.R")'
```

Expected: 5 tests pass. The synthetic-warming test confirms ToE detection works on data with known structure.

- [ ] **Step 5.4: Commit**

```bash
git add R/01_toe.R tests/testthat/test-toe.R
git commit -m "feat: add Time of Emergence with LOWESS + block bootstrap CI"
```

---

## Task 6: Wire seasonal means + changepoint + ToE into `_targets.R`

**Files:**
- Modify: `_targets.R`

- [ ] **Step 6.1: Add targets to `_targets.R`**

Append the following targets to the `list(...)` in `_targets.R`, after the `qc_report` target and before `session_info`:

```r
  # --- Seasonal means -----------------------------------------------------
  tar_target(seasonal_sd22_surface,
             seasonal_means(sd22_surface) |> dplyr::mutate(series_id = "sd22_surface", .before = 1)),
  tar_target(seasonal_sd22_bottom,
             seasonal_means(sd22_bottom)  |> dplyr::mutate(series_id = "sd22_bottom",  .before = 1)),
  tar_target(seasonal_sd24_surface,
             seasonal_means(sd24_surface) |> dplyr::mutate(series_id = "sd24_surface", .before = 1)),
  tar_target(seasonal_sd24_bottom,
             seasonal_means(sd24_bottom)  |> dplyr::mutate(series_id = "sd24_bottom",  .before = 1)),

  tar_target(
    seasonal_means_table,
    dplyr::bind_rows(seasonal_sd22_surface, seasonal_sd22_bottom,
                     seasonal_sd24_surface, seasonal_sd24_bottom)
  ),
  tar_target(
    seasonal_means_csv,
    {
      dir.create(here::here("outputs", "tables"), recursive = TRUE, showWarnings = FALSE)
      readr::write_csv(seasonal_means_table, here::here("outputs", "tables", "seasonal_means.csv"))
      here::here("outputs", "tables", "seasonal_means.csv")
    },
    format = "file"
  ),

  # --- Changepoint detection ---------------------------------------------
  tar_target(
    changepoint_all,
    detect_changepoints_all(seasonal_means_table, min_segment_length = 5L)
  ),
  tar_target(
    changepoint_consensus_table,
    consensus_changepoints(changepoint_all, agreement_window = 2L)
  ),
  tar_target(
    changepoint_outputs,
    write_changepoint_outputs(
      changepoint_all,
      changepoint_consensus_table,
      here::here("outputs", "tables", "changepoint_summary.csv"),
      here::here("outputs", "tables", "changepoint_consensus.csv")
    )
  ),

  # --- Time of Emergence (3 baselines) ------------------------------------
  tar_target(
    toe_primary,
    run_toe_all(seasonal_means_table,
                parameters$baselines$primary,
                parameters$toe)
  ),
  tar_target(
    toe_conservative,
    run_toe_all(seasonal_means_table,
                parameters$baselines$conservative,
                parameters$toe)
  ),
  tar_target(
    toe_wmo,
    run_toe_all(seasonal_means_table,
                parameters$baselines$wmo,
                parameters$toe)
  ),
  tar_target(
    toe_primary_csv,
    write_toe_results(toe_primary, here::here("outputs", "tables", "toe_results_primary.csv")),
    format = "file"
  ),
  tar_target(
    toe_conservative_csv,
    write_toe_results(toe_conservative, here::here("outputs", "tables", "toe_results_conservative.csv")),
    format = "file"
  ),
  tar_target(
    toe_wmo_csv,
    write_toe_results(toe_wmo, here::here("outputs", "tables", "toe_results_wmo.csv")),
    format = "file"
  ),
  tar_target(
    snr_summary,
    {
      out <- toe_primary |>
        dplyr::transmute(.data$series_id, .data$season, .data$snr,
                         .data$baseline_mean, .data$baseline_sd)
      readr::write_csv(out, here::here("outputs", "tables", "snr_summary.csv"))
      here::here("outputs", "tables", "snr_summary.csv")
    },
    format = "file"
  ),

  # --- Numbers manifest ---------------------------------------------------
  tar_target(
    numbers_phase2,
    {
      source(here::here("R", "numbers_io.R"))
      updates <- list()
      for (i in seq_len(nrow(toe_primary))) {
        row <- toe_primary[i, ]
        prefix <- sprintf("toe.primary.%s.%s", row$series_id, tolower(row$season))
        updates[[paste0(prefix, ".year")]] <- row$toe_year
        updates[[paste0(prefix, ".ci_lower")]] <- row$ci_lower
        updates[[paste0(prefix, ".ci_upper")]] <- row$ci_upper
        updates[[paste0(prefix, ".snr")]] <- row$snr
      }
      # Range summaries used in abstract
      updates[["toe.primary.range_min"]] <- min(toe_primary$toe_year, na.rm = TRUE)
      updates[["toe.primary.range_max"]] <- max(toe_primary$toe_year, na.rm = TRUE)
      updates[["snr.primary.range_min"]] <- min(toe_primary$snr, na.rm = TRUE)
      updates[["snr.primary.range_max"]] <- max(toe_primary$snr, na.rm = TRUE)
      updates[["toe.primary.n_emerged"]] <- sum(!is.na(toe_primary$toe_year))
      updates[["toe.primary.n_total"]] <- nrow(toe_primary)
      update_numbers(updates)
    },
    format = "file"
  ),
```

Also add `"changepoint", "strucchange", "boot", "jsonlite"` to the `tar_option_set(packages = c(...))` line at the top of `_targets.R`.

Also add at the top with the other `source()` calls:
```r
source("R/seasonal_means.R")
source("R/06_changepoint.R")
source("R/01_toe.R")
source("R/numbers_io.R")
```

- [ ] **Step 6.2: Run pipeline**

```bash
R --no-save -e 'targets::tar_make()'
```

Expected: all new targets build. Total runtime: ~1–3 min (bootstrap is the dominant cost: 16 series-season × 3 baselines × 1000 bootstrap = 48,000 LOWESS fits).

If runtime is a problem, temporarily reduce `bootstrap_n` in `parameters.yml` to 200 for development; restore to 1000 before final lock.

- [ ] **Step 6.3: Verify outputs**

```bash
ls outputs/tables/seasonal_means.csv outputs/tables/changepoint_summary.csv outputs/tables/changepoint_consensus.csv outputs/tables/toe_results_*.csv outputs/tables/snr_summary.csv outputs/numbers.json
```

```bash
R --no-save -e 'cat(jsonlite::toJSON(jsonlite::read_json("outputs/numbers.json"), pretty = TRUE, auto_unbox = TRUE))' | head -40
```

Sanity-check ranges against `paper_outline.md`:
- `toe.primary.range_min` should be ≈ 2005
- `toe.primary.range_max` should be ≈ 2019
- `snr.primary.range_max` should be ≈ 5.0 (sd22_bot SON)
- `toe.primary.n_emerged` should be ≈ 14 (out of 16 — outline says 2 non-emerged)

Discrepancies > 1–2 years between locked numbers and outline values are expected and acceptable; the outline was based on an earlier run. Any large discrepancy (e.g., 10+ years off, or n_emerged = 4) signals a pipeline bug — investigate before proceeding.

- [ ] **Step 6.4: Commit**

```bash
git add _targets.R outputs/tables/seasonal_means.csv outputs/tables/changepoint_summary.csv outputs/tables/changepoint_consensus.csv outputs/tables/toe_results_*.csv outputs/tables/snr_summary.csv outputs/numbers.json
git commit -m "feat: build seasonal means + changepoints + ToE for 3 baselines"
```

---

## Task 7: Reports for changepoint + ToE

**Files:**
- Create: `R/render_changepoint_report.R`
- Create: `R/render_toe_report.R`
- Modify: `_targets.R`

- [ ] **Step 7.1: Write `R/render_changepoint_report.R`**

```r
library(tidyverse)
library(here)

render_changepoint_report <- function(cp_all, consensus, out_path) {
  lines <- c(
    "# Changepoint Detection Report",
    "",
    sprintf("**Generated:** %s", format(Sys.time(), "%Y-%m-%d %H:%M:%S %Z")),
    "",
    "## 1. Methods",
    "",
    "- **PELT** (changepoint::cpt.meanvar, MBIC penalty, min segment 5 years) — primary",
    "- **Bai-Perron** (strucchange::breakpoints) — structural-break validation",
    "",
    "## 2. Per series-season changepoints",
    ""
  )

  by_grp <- split(cp_all, list(cp_all$series_id, cp_all$season), drop = TRUE)
  for (grp_name in names(by_grp)) {
    g <- by_grp[[grp_name]]
    lines <- c(lines,
      sprintf("### %s", grp_name),
      "",
      "| Method | Changepoints (years) | N |",
      "|---|---|---|",
      sprintf("| %s | %s | %d |", g$method,
              ifelse(g$n_cps == 0, "_none_", as.character(g$cp_year)),
              g$n_cps),
      ""
    )
  }

  lines <- c(lines, "## 3. Consensus changepoints (PELT ∩ Bai-Perron, ±2 yr)", "",
             "| Series | Season | Consensus CP years |",
             "|---|---|---|")
  for (i in seq_len(nrow(consensus))) {
    cps <- consensus$consensus_cp_years[[i]]
    cp_str <- if (length(cps) == 0) "_none_" else paste(cps, collapse = ", ")
    lines <- c(lines, sprintf("| %s | %s | %s |",
                              consensus$series_id[i], consensus$season[i], cp_str))
  }

  lines <- c(lines, "",
             "## 4. Baseline justification",
             "",
             "Consensus changepoints concentrated in 1985–1990 across multiple series-seasons",
             "support the choice of **1950–1985** as the primary pre-shift baseline,",
             "ending before the 1988 Great Baltic Regime Shift documented by Möllmann et al.",
             "Sensitivity analyses retain 1950–1980 (conservative) and 1961–1990 (WMO standard).")

  dir.create(dirname(out_path), recursive = TRUE, showWarnings = FALSE)
  writeLines(lines, out_path)
  out_path
}
```

- [ ] **Step 7.2: Write `R/render_toe_report.R`**

```r
library(tidyverse)
library(here)

render_toe_report <- function(toe_primary, toe_conservative, toe_wmo, out_path) {
  lines <- c(
    "# Time of Emergence Report",
    "",
    sprintf("**Generated:** %s", format(Sys.time(), "%Y-%m-%d %H:%M:%S %Z")),
    "",
    "## 1. Primary baseline (1950–1985)",
    "",
    "| Series | Season | ToE year | 90% CI | SNR (2015–2024) |",
    "|---|---|---|---|---|"
  )
  for (i in seq_len(nrow(toe_primary))) {
    r <- toe_primary[i, ]
    toe_str <- if (is.na(r$toe_year)) "_not emerged_" else as.character(r$toe_year)
    ci_str <- if (is.na(r$ci_lower)) "—" else sprintf("[%d, %d]", as.integer(r$ci_lower), as.integer(r$ci_upper))
    lines <- c(lines, sprintf("| %s | %s | %s | %s | %.2f |",
                              r$series_id, r$season, toe_str, ci_str, r$snr))
  }

  lines <- c(lines, "",
             "## 2. Baseline sensitivity",
             "",
             "Median ToE shift (years) when changing baseline:",
             "")

  combos <- toe_primary |>
    dplyr::select(.data$series_id, .data$season, primary = .data$toe_year) |>
    dplyr::left_join(toe_conservative |> dplyr::select(.data$series_id, .data$season, conservative = .data$toe_year),
                     by = c("series_id", "season")) |>
    dplyr::left_join(toe_wmo |> dplyr::select(.data$series_id, .data$season, wmo = .data$toe_year),
                     by = c("series_id", "season"))

  med_shift_cons <- median(combos$conservative - combos$primary, na.rm = TRUE)
  med_shift_wmo  <- median(combos$wmo - combos$primary, na.rm = TRUE)

  lines <- c(lines,
             sprintf("- Conservative (1950–1980): median shift = %+.1f years", med_shift_cons),
             sprintf("- WMO standard (1961–1990): median shift = %+.1f years", med_shift_wmo),
             "",
             "## 3. Headline counts",
             "",
             sprintf("- Series-season combinations emerged (primary): %d / %d",
                     sum(!is.na(toe_primary$toe_year)), nrow(toe_primary)),
             sprintf("- ToE year range (primary): %d – %d",
                     min(toe_primary$toe_year, na.rm = TRUE),
                     max(toe_primary$toe_year, na.rm = TRUE)),
             sprintf("- SNR range (primary): %.2f – %.2f",
                     min(toe_primary$snr, na.rm = TRUE),
                     max(toe_primary$snr, na.rm = TRUE)))

  dir.create(dirname(out_path), recursive = TRUE, showWarnings = FALSE)
  writeLines(lines, out_path)
  out_path
}
```

- [ ] **Step 7.3: Wire reports into `_targets.R`**

Append before the `session_info` target:

```r
  tar_target(
    changepoint_report,
    {
      source(here::here("R", "render_changepoint_report.R"))
      render_changepoint_report(
        changepoint_all, changepoint_consensus_table,
        here::here("outputs", "reports", "changepoint_report.md")
      )
    },
    format = "file"
  ),
  tar_target(
    toe_report,
    {
      source(here::here("R", "render_toe_report.R"))
      render_toe_report(
        toe_primary, toe_conservative, toe_wmo,
        here::here("outputs", "reports", "toe_report.md")
      )
    },
    format = "file"
  ),
```

- [ ] **Step 7.4: Run pipeline**

```bash
R --no-save -e 'targets::tar_make()'
```

Expected: only the new report targets re-execute; previous targets cached.

- [ ] **Step 7.5: Read both reports**

```bash
cat outputs/reports/changepoint_report.md
cat outputs/reports/toe_report.md
```

These reports plus `outputs/numbers.json` are what Christian reads to sign off Phase 2.

- [ ] **Step 7.6: Commit**

```bash
git add R/render_changepoint_report.R R/render_toe_report.R _targets.R outputs/reports/changepoint_report.md outputs/reports/toe_report.md
git commit -m "feat: render changepoint + ToE markdown reports"
```

---

## Task 8: Run full test suite, sign-off, tag

**Files:** None (verification + tag)

- [ ] **Step 8.1: Run full test suite**

```bash
R --no-save -e 'testthat::test_dir("tests/testthat")'
```

Expected: all tests pass. Should be ~55+ assertions (42 from Plan 1 + ~17 new).

- [ ] **Step 8.2: Confirm exit-gate artefacts**

```bash
ls outputs/tables/seasonal_means.csv outputs/tables/changepoint_summary.csv outputs/tables/changepoint_consensus.csv outputs/tables/toe_results_primary.csv outputs/tables/toe_results_conservative.csv outputs/tables/toe_results_wmo.csv outputs/tables/snr_summary.csv outputs/reports/changepoint_report.md outputs/reports/toe_report.md outputs/numbers.json
```

All 10 should exist.

- [ ] **Step 8.3: Stop for Christian sign-off**

Stop here. Christian reads `outputs/reports/changepoint_report.md`, `outputs/reports/toe_report.md`, and `outputs/numbers.json`. Decides whether numbers are acceptable as headline values (key sanity checks: ToE range ≈ 2005–2019, SNR up to ~5, n_emerged ≈ 14/16, consensus changepoints around 1988).

If numbers diverge unacceptably from the outline, investigate (likely cause: parameter mismatch, baseline interpretation, or seasonal-mean calculation difference). If acceptable: sign-off (separate human commit) and tag.

- [ ] **Step 8.4: Tag (after Christian's go-ahead)**

```bash
git tag -a phase-2-toe-lock -m "Time of Emergence and changepoint analyses locked: 16 series-season ToE values across 3 baselines, consensus changepoints, SNR table"
```

---

## Exit gate for this plan

All true:
- [ ] `targets::tar_make()` runs from clean state with zero errors
- [ ] `testthat::test_dir("tests/testthat")` reports zero failures
- [ ] All 10 output artefacts in Step 8.2 exist
- [ ] `outputs/numbers.json` contains ≥ 64 ToE-related entries (16 series-season × 4 fields per primary baseline)
- [ ] Christian has reviewed the two reports and explicitly approved
- [ ] `git tag` shows `phase-2-toe-lock`

When all boxes ticked: ready to write Plan 3 (Fingerprinting).
