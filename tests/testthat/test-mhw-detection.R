library(testthat)
library(here)
source(here("R", "03_mhw_detection.R"))

test_that("detect_mhw_events identifies events in synthetic warm spike", {
  set.seed(1)
  base_dates <- seq(as.Date("1980-01-01"), as.Date("2010-12-31"), by = "day")
  base_temp  <- 10 + 5 * sin(2 * pi * lubridate::yday(base_dates) / 365.25) +
                stats::rnorm(length(base_dates), sd = 0.5)
  spike_idx <- which(base_dates >= as.Date("2005-07-01") &
                     base_dates <= as.Date("2005-07-10"))
  base_temp[spike_idx] <- base_temp[spike_idx] + 5
  df <- tibble::tibble(date = base_dates, temp_c = base_temp)
  events <- detect_mhw_events(df, climatology_period = c(1980, 2010))
  expect_true(nrow(events) > 0)
  expect_true(any(events$date_start <= as.Date("2005-07-10") &
                  events$date_end   >= as.Date("2005-07-01")))
})
