library(testthat)
library(yaml)

test_that("parameters.yml loads and has expected top-level keys", {
  cfg <- yaml::read_yaml(here::here("config", "parameters.yml"))
  expected_keys <- c(
    "baselines", "toe", "fingerprinting", "mhw",
    "probabilistic", "event_attribution", "eva",
    "counterfactual", "random_seed_global"
  )
  expect_setequal(names(cfg), expected_keys)
})

test_that("baseline periods are valid year ranges", {
  cfg <- yaml::read_yaml(here::here("config", "parameters.yml"))
  for (b in c("primary", "conservative", "wmo")) {
    rng <- cfg$baselines[[b]]
    expect_length(rng, 2)
    expect_true(rng[1] < rng[2])
    expect_true(rng[1] >= 1950 && rng[2] <= 2024)
  }
})

test_that("DLM is the headline fingerprinting method", {
  cfg <- yaml::read_yaml(here::here("config", "parameters.yml"))
  expect_equal(cfg$fingerprinting$dlm$package, "KFAS")
})

test_that("counterfactual primary drivers include GMST and AMO", {
  cfg <- yaml::read_yaml(here::here("config", "parameters.yml"))
  expect_setequal(cfg$counterfactual$primary_drivers, c("GMST", "AMO"))
})

test_that("EVA classification is non_stationary as primary", {
  cfg <- yaml::read_yaml(here::here("config", "parameters.yml"))
  expect_equal(cfg$eva$classification, "non_stationary")
})

test_that("series.yml defines exactly 4 series with required fields", {
  s <- yaml::read_yaml(here::here("config", "series.yml"))
  expect_length(s$series, 4)
  required_fields <- c("id", "subdivision", "depth", "region_label", "canonical_path")
  for (series in s$series) {
    expect_setequal(intersect(names(series), required_fields), required_fields)
  }
  ids <- vapply(s$series, function(x) x$id, character(1))
  expect_setequal(ids, c("sd22_surface", "sd22_bottom", "sd24_surface", "sd24_bottom"))
})

test_that("date range covers 1950-01-01 to 2024-12-31", {
  s <- yaml::read_yaml(here::here("config", "series.yml"))
  expect_equal(as.character(s$date_range$start), "1950-01-01")
  expect_equal(as.character(s$date_range$end), "2024-12-31")
})
