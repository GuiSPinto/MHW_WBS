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
  # All complete seasons (MAM/JJA/SON 1950 & 1951, DJF 1951) should have completeness >= 0.60
  expect_true(all(out$completeness >= 0.60))
  # Expected: 1950 MAM/JJA/SON, 1951 DJF/MAM/JJA/SON = 7 seasons (DJF 1950 has no Dec1949,
  # only Jan+Feb 1950 = 59/90 = 0.65 ≥ 0.60 — included; DJF 1952 from Dec 1951 only = 31/90 = 0.34 — excluded)
  expect_gte(nrow(out), 7L)
})

test_that("seasonal_means drops low-completeness seasons", {
  df <- tibble::tibble(
    date = c(as.Date("1950-03-01"), as.Date("1950-03-02")),
    temp_c = c(5, 6)
  )
  out <- seasonal_means(df, min_completeness = 0.60)
  expect_equal(nrow(out), 0L)
})
