library(jsonlite)

#' Format a number for injection into manuscript text.
format_num <- function(x) {
  if (is.null(x)) return("?")
  if (is.list(x) && length(x) == 0L) return("n.e.")  # not emerged / NA from JSON
  if (length(x) == 1 && (is.na(x) || (is.list(x) && is.null(x[[1]])))) return("?")
  if (is.character(x) || is.logical(x)) return(as.character(x))
  if (length(x) > 1) return(paste(vapply(x, format_num, character(1)), collapse = ", "))
  if (is.integer(x) || (is.numeric(x) && x == as.integer(x) && abs(x) < 1e6)) {
    return(format(as.integer(x)))
  }
  if (abs(x) < 1) return(formatC(x, digits = 3, format = "f"))
  if (abs(x) < 100) return(formatC(x, digits = 2, format = "f"))
  formatC(x, digits = 1, format = "f")
}

#' Replace all {{num:key}} placeholders with formatted values from numbers.json.
inject_numbers <- function(template_path, numbers_path, out_path) {
  template <- readLines(template_path, warn = FALSE)
  numbers <- jsonlite::read_json(numbers_path, simplifyVector = TRUE)

  text <- paste(template, collapse = "\n")
  missing <- character(0)

  m <- gregexpr("\\{\\{num:([^}]+)\\}\\}", text, perl = TRUE)
  matches <- regmatches(text, m)[[1]]
  if (length(matches) > 0) {
    for (full in unique(matches)) {
      key <- sub("\\{\\{num:([^}]+)\\}\\}", "\\1", full)
      val <- numbers[[key]]
      if (is.null(val)) {
        missing <- c(missing, key)
        repl <- sprintf("[?MISSING:%s]", key)
      } else {
        repl <- format_num(val)
      }
      text <- gsub(full, repl, text, fixed = TRUE)
    }
  }

  if (length(missing) > 0) {
    message(sprintf("Injected %d unique placeholders. Missing keys (%d): %s",
                    length(unique(matches)), length(unique(missing)),
                    paste(unique(missing), collapse = ", ")))
  } else {
    message(sprintf("Injected %d unique placeholders. No missing keys.",
                    length(unique(matches))))
  }

  dir.create(dirname(out_path), recursive = TRUE, showWarnings = FALSE)
  writeLines(text, out_path)
  out_path
}
