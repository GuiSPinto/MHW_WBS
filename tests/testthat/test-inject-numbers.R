library(testthat)
library(here)
source(here("R", "inject_numbers.R"))

test_that("format_num formats integers, small floats, large floats appropriately", {
  expect_equal(format_num(42L), "42")
  expect_equal(format_num(0.123), "0.123")
  expect_equal(format_num(2.5), "2.50")
  expect_equal(format_num(150.0), "150")
  expect_equal(format_num(NA), "?")
  expect_equal(format_num(NULL), "?")
  expect_equal(format_num("text"), "text")
  expect_equal(format_num(TRUE), "TRUE")
})

test_that("inject_numbers replaces placeholders from JSON manifest", {
  td <- tempdir()
  template <- file.path(td, "template.md")
  numbers <- file.path(td, "numbers.json")
  out <- file.path(td, "out.md")

  writeLines(c(
    "# Test", "",
    "ToE range: {{num:toe.primary.range_min}} to {{num:toe.primary.range_max}}.",
    "Detected: {{num:toe.primary.n_emerged}} of {{num:toe.primary.n_total}}."
  ), template)

  jsonlite::write_json(list(
    "toe.primary.range_min" = 2005,
    "toe.primary.range_max" = 2019,
    "toe.primary.n_emerged" = 14,
    "toe.primary.n_total" = 16
  ), numbers, auto_unbox = TRUE)

  inject_numbers(template, numbers, out)
  result <- paste(readLines(out), collapse = "\n")
  expect_match(result, "ToE range: 2005 to 2019")
  expect_match(result, "Detected: 14 of 16")
})

test_that("inject_numbers marks missing keys with [?MISSING:key]", {
  td <- tempdir()
  template <- file.path(td, "template2.md")
  numbers  <- file.path(td, "numbers2.json")
  out      <- file.path(td, "out2.md")

  writeLines("X = {{num:nonexistent.key}}", template)
  jsonlite::write_json(list("a" = 1), numbers, auto_unbox = TRUE)

  out_path <- inject_numbers(template, numbers, out)
  result <- readLines(out_path)
  expect_match(result, "MISSING:nonexistent.key", fixed = FALSE)
})
