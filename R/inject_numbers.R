library(jsonlite)
library(readr)
library(dplyr)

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

#' Render a CSV (relative to outputs/tables/) as a markdown table.
#' Optional cols= subset, max_rows= cap, digits= numeric formatting.
render_csv_as_table <- function(csv_name, cols = NULL, max_rows = NULL, digits = 2,
                                 tables_dir = here::here("outputs", "tables")) {
  path <- file.path(tables_dir, csv_name)
  if (!file.exists(path)) {
    return(sprintf("[?MISSING-TABLE: %s not found]", csv_name))
  }
  df <- readr::read_csv(path, show_col_types = FALSE)
  if (!is.null(cols)) {
    keep <- intersect(cols, names(df))
    if (length(keep) > 0L) df <- df[, keep, drop = FALSE]
  }
  if (!is.null(max_rows) && nrow(df) > max_rows) {
    df <- df[seq_len(max_rows), , drop = FALSE]
  }
  # Format numerics; integer-valued columns rendered without decimals.
  for (j in seq_along(df)) {
    col <- df[[j]]
    if (is.numeric(col)) {
      non_na <- col[!is.na(col)]
      is_intish <- length(non_na) > 0 && all(non_na == as.integer(non_na))
      df[[j]] <- ifelse(is.na(col), "—",
                         if (is_intish) format(as.integer(col))
                         else formatC(col, digits = digits, format = "f"))
    } else {
      df[[j]] <- as.character(col)
      df[[j]][is.na(df[[j]])] <- "—"
    }
  }
  # Markdown table
  hdr <- paste0("| ", paste(names(df), collapse = " | "), " |")
  sep <- paste0("|", paste(rep("---", ncol(df)), collapse = "|"), "|")
  rows <- apply(df, 1, function(r) paste0("| ", paste(r, collapse = " | "), " |"))
  paste(c(hdr, sep, rows), collapse = "\n")
}

#' Parse a {{table:csv_name|cols=...|max_rows=...|digits=...}} placeholder
#' into named arguments and render.
parse_table_placeholder <- function(spec) {
  parts <- strsplit(spec, "\\|")[[1]]
  csv_name <- parts[1]
  args <- list()
  if (length(parts) > 1) {
    for (kv in parts[-1]) {
      m <- regmatches(kv, regexec("^([a-zA-Z_]+)=(.+)$", kv))[[1]]
      if (length(m) == 3) {
        key <- m[2]; val <- m[3]
        if (key == "cols") args[[key]] <- strsplit(val, ",")[[1]]
        else if (key %in% c("max_rows", "digits")) args[[key]] <- as.integer(val)
      }
    }
  }
  do.call(render_csv_as_table, c(list(csv_name = csv_name), args))
}

#' Replace all {{num:key}} and {{table:...}} placeholders.
inject_numbers <- function(template_path, numbers_path, out_path) {
  template <- readLines(template_path, warn = FALSE)
  numbers <- jsonlite::read_json(numbers_path, simplifyVector = TRUE)

  text <- paste(template, collapse = "\n")
  missing <- character(0)

  # Tables first (so num placeholders inside table specs aren't double-substituted)
  tm <- gregexpr("\\{\\{table:([^}]+)\\}\\}", text, perl = TRUE)
  table_matches <- regmatches(text, tm)[[1]]
  if (length(table_matches) > 0) {
    for (full in unique(table_matches)) {
      spec <- sub("\\{\\{table:([^}]+)\\}\\}", "\\1", full)
      repl <- parse_table_placeholder(spec)
      text <- gsub(full, repl, text, fixed = TRUE)
    }
  }

  # Numbers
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
    message(sprintf("Injected %d numbers + %d tables. Missing num keys (%d): %s",
                    length(unique(matches)), length(unique(table_matches)),
                    length(unique(missing)),
                    paste(unique(missing), collapse = ", ")))
  } else {
    message(sprintf("Injected %d numbers + %d tables. No missing keys.",
                    length(unique(matches)), length(unique(table_matches))))
  }

  dir.create(dirname(out_path), recursive = TRUE, showWarnings = FALSE)
  writeLines(text, out_path)
  out_path
}
