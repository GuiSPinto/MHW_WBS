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
