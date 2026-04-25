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
