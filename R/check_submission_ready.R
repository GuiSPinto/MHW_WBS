library(here)

#' Run all pre-submission gates. Returns a tibble with check name + pass/fail + msg.
check_submission_ready <- function() {
  checks <- list()

  # Test suite — run silently and count failures
  ts_pass <- TRUE
  ts_msg <- "tests not run"
  tryCatch({
    res <- testthat::test_dir(here::here("tests", "testthat"),
                               reporter = "silent")
    df <- as.data.frame(res)
    n_fail <- sum(df$failed, na.rm = TRUE)
    ts_pass <- n_fail == 0
    ts_msg <- sprintf("%d test failures across %d tests", n_fail, sum(df$nb, na.rm = TRUE))
  }, error = function(e) {
    ts_pass <<- FALSE
    ts_msg <<- sprintf("test runner error: %s", conditionMessage(e))
  })
  checks[["tests_pass"]] <- list(pass = ts_pass, msg = ts_msg)

  required <- c(
    "submission/main_text.md",
    "submission/cover_letter.md",
    "submission/README.md",
    "submission/numbers.json",
    "submission/figures/fig_01_toe.pdf",
    "submission/figures/fig_02_fingerprinting.pdf",
    "submission/figures/fig_03_mhw_risk.pdf",
    "submission/figures/fig_04_event_attribution.pdf",
    "submission/figures/fig_05_record_shattering.pdf"
  )
  missing <- required[!file.exists(here::here(required))]
  checks[["files_present"]] <- list(
    pass = length(missing) == 0,
    msg = if (length(missing) == 0) "all present"
          else paste("missing:", paste(missing, collapse = ", "))
  )

  if (file.exists(here::here("submission", "main_text.md"))) {
    text <- paste(readLines(here::here("submission", "main_text.md"), warn = FALSE),
                  collapse = "\n")
    n_missing <- length(regmatches(text, gregexpr("\\[\\?MISSING:[^]]+\\]", text))[[1]])
    checks[["placeholders_filled"]] <- list(
      pass = n_missing == 0,
      msg = sprintf("%d unfilled placeholders", n_missing))
  }

  if (file.exists(here::here("submission", "main_text.md"))) {
    lines <- readLines(here::here("submission", "main_text.md"), warn = FALSE)
    # Main text in NCC format: from start of body (after second `---` divider)
    # up to "## Online content" or "## Methods", excluding figure captions and Table 1
    div_idx <- which(grepl("^---\\s*$", lines))
    online_idx <- grep("^## Online content", lines)
    methods_idx <- grep("^## Methods", lines)
    start_idx <- if (length(div_idx) >= 2) div_idx[2] + 1 else 1
    end_idx <- min(c(online_idx, methods_idx, length(lines)), na.rm = TRUE) - 1
    if (start_idx < end_idx) {
      body <- lines[start_idx:end_idx]
      # Remove image markdown ![..](..) — captions count separately in NCC limits
      body_text <- paste(body, collapse = " ")
      body_text <- gsub("!\\[[^]]*\\]\\([^)]*\\)", "", body_text)
      # Remove markdown table rows
      body_text <- gsub("\\|[^\\n]*\\|", "", body_text)
      n_words <- length(strsplit(trimws(body_text), "\\s+")[[1]])
      checks[["word_count"]] <- list(
        pass = n_words <= 3000,
        msg = sprintf("main text %d words (NCC limit ≤3000)", n_words))
    } else {
      checks[["word_count"]] <- list(pass = FALSE, msg = "could not delimit main text")
    }
  }

  rb <- here::here("submission", "audit_trail", "external_review_signoff.md")
  checks[["external_review"]] <- list(
    pass = file.exists(rb),
    msg = if (file.exists(rb)) "external review sign-off present"
          else "external review sign-off missing — see SUBMISSION_RUNBOOK.md")

  if (file.exists(here::here("submission", "README.md"))) {
    rd <- paste(readLines(here::here("submission", "README.md")), collapse = "\n")
    has_placeholder <- grepl("\\[to be minted at submission\\]", rd)
    checks[["zenodo_doi"]] <- list(
      pass = !has_placeholder,
      msg = if (!has_placeholder) "Zenodo DOI updated"
            else "Zenodo DOI still placeholder — mint at submission")
  }

  res <- tibble::tibble(
    check = names(checks),
    pass = vapply(checks, function(c) c$pass, logical(1)),
    message = vapply(checks, function(c) c$msg, character(1))
  )

  cat("\n=== Pre-submission readiness ===\n")
  print(res, n = Inf)
  cat(sprintf("\n%d / %d checks pass\n", sum(res$pass), nrow(res)))
  invisible(res)
}
