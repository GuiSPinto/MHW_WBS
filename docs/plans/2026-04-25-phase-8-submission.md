# NCC Pipeline — Plan 8: External Review + Submission Package

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build the submission package: a single `submission/` directory containing everything Gui needs to upload to NCC, plus a runbook that captures the human-side workflow (external review → revisions → DOI minting → GitHub publish → submission).

**Architecture:** Two scriptable artefacts — `R/build_submission_package.R` (assembles `submission/`) and `R/check_submission_ready.R` (validates pre-submission gates). Three runbooks (`SUBMISSION_RUNBOOK.md`, `EXTERNAL_REVIEW_BRIEF.md`, `RESPONSE_TO_REVIEWERS_TEMPLATE.md`) document human steps.

**Spec covered:** Phases 6 + 7 of design spec.

**Working directory:** `/Users/christianmollmann/Documents/Papers/Gui/final_analyses/ncc_pipeline/`

**Depends on:** `phase-7-draft-lock` git tag.

**Handoff context:** From spec §2 — "Christian (with Claude-Code assistance) builds the canonical pipeline … through Phase 5. Gui takes over from Phase 6: lead-author revisions, external-review coordination, and submission packaging." So this plan's scriptable parts can be auto-built; the runbooks are for Gui to follow.

---

## Task 1: Build the submission packager

**File:** `R/build_submission_package.R`

```r
library(here)
library(fs)

#' Assemble the submission package into submission/.
#' Copies the manuscript, figures, key tables, code-availability artefacts.
build_submission_package <- function(out_dir = here::here("submission")) {
  fs::dir_create(out_dir, recurse = TRUE)
  fs::dir_create(file.path(out_dir, "figures"))
  fs::dir_create(file.path(out_dir, "extended_data"))
  fs::dir_create(file.path(out_dir, "supplementary_tables"))

  # Manuscript
  fs::file_copy(here::here("manuscript", "draft.md"),
                 file.path(out_dir, "main_text.md"), overwrite = TRUE)
  fs::file_copy(here::here("manuscript", "cover_letter.md"),
                 file.path(out_dir, "cover_letter.md"), overwrite = TRUE)

  # Main figures (PDF + PNG)
  fig_files <- list.files(here::here("outputs", "figures", "main"),
                          pattern = "\\.(pdf|png)$", full.names = TRUE)
  fs::file_copy(fig_files, file.path(out_dir, "figures"), overwrite = TRUE)

  # Supplementary tables — copy core CSVs that the manuscript cites
  supp_csvs <- c(
    "toe_results_primary.csv",
    "toe_results_conservative.csv",
    "toe_results_wmo.csv",
    "snr_summary.csv",
    "fingerprinting_dlm_seasonal.csv",
    "fingerprinting_dlm_seasonal_summary.csv",
    "fingerprinting_dlm.csv",
    "fingerprinting_tls.csv",
    "fingerprinting_of.csv",
    "counterfactual_summary.csv",
    "probabilistic_attribution.csv",
    "mhw_pre_post_toe.csv",
    "mhw_events.csv",
    "eva_return_levels.csv",
    "eva_nonstationary.csv",
    "record_shattering_classification.csv",
    "event_attribution_main.csv",
    "event_attribution_grid.csv",
    "changepoint_summary.csv",
    "changepoint_consensus.csv",
    "data_provenance.csv"
  )
  for (csv in supp_csvs) {
    src <- here::here("outputs", "tables", csv)
    if (file.exists(src)) {
      fs::file_copy(src, file.path(out_dir, "supplementary_tables", csv),
                     overwrite = TRUE)
    }
  }

  # numbers manifest (for reviewer transparency)
  fs::file_copy(here::here("outputs", "numbers.json"),
                 file.path(out_dir, "numbers.json"), overwrite = TRUE)

  # Reports (as supplementary methods detail)
  reports <- list.files(here::here("outputs", "reports"),
                        pattern = "\\.md$", full.names = TRUE)
  fs::file_copy(reports, file.path(out_dir, "extended_data"), overwrite = TRUE)

  # Spec + plans (for full reproducibility audit trail)
  fs::dir_create(file.path(out_dir, "audit_trail"))
  fs::file_copy(here::here("docs", "2026-04-24-ncc-pipeline-design.md"),
                 file.path(out_dir, "audit_trail", "design_spec.md"),
                 overwrite = TRUE)
  plan_files <- list.files(here::here("docs", "plans"),
                           pattern = "\\.md$", full.names = TRUE)
  fs::file_copy(plan_files, file.path(out_dir, "audit_trail"), overwrite = TRUE)

  # README pointing to GitHub + Zenodo
  readme <- c(
    "# NCC Submission Package",
    "",
    sprintf("**Built:** %s", format(Sys.time(), "%Y-%m-%d %H:%M:%S %Z")),
    "",
    "## Contents",
    "",
    "- `main_text.md` — manuscript main text",
    "- `cover_letter.md` — cover letter to editor",
    "- `figures/` — Figures 1–5 (PDF + 600 dpi PNG)",
    "- `extended_data/` — methodological reports for each pipeline layer",
    "- `supplementary_tables/` — data tables underlying figures and numbers",
    "- `numbers.json` — machine-readable manifest of every numerical claim",
    "- `audit_trail/` — design spec + 8 implementation plans showing pipeline derivation",
    "",
    "## Reproducibility",
    "",
    "Full pipeline at: <https://github.com/USERNAME/ncc_pipeline>",
    "Zenodo DOI: [to be minted at submission]",
    "",
    "Reproduce all numbers, tables, and figures with one command:",
    "",
    "```bash",
    "git clone https://github.com/USERNAME/ncc_pipeline.git",
    "cd ncc_pipeline",
    "R -e 'renv::restore(); targets::tar_make()'",
    "```",
    "",
    "R version 4.5.3, package versions pinned in `renv.lock`,",
    "random seed 20260424."
  )
  writeLines(readme, file.path(out_dir, "README.md"))

  invisible(out_dir)
}
```

---

## Task 2: Pre-submission checks

**File:** `R/check_submission_ready.R`

```r
library(here)

#' Run all pre-submission gates. Returns a tibble with check name + pass/fail + msg.
check_submission_ready <- function() {
  checks <- list()

  # Test suite
  ts <- tryCatch(testthat::test_dir(here::here("tests", "testthat"),
                                     reporter = testthat::SilentReporter$new()),
                 error = function(e) NULL)
  failures <- if (is.null(ts)) NA else sum(vapply(ts, function(x) length(x$results) - sum(vapply(x$results, function(r) inherits(r, "expectation_success"), logical(1))), integer(1)))
  checks[["tests_pass"]] <- list(pass = !is.null(ts) && failures == 0,
                                  msg = sprintf("%s test failures", failures))

  # All required files exist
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
  checks[["files_present"]] <- list(pass = length(missing) == 0,
                                     msg = if (length(missing) == 0) "all present"
                                           else paste("missing:", paste(missing, collapse = ", ")))

  # No unfilled placeholders in main_text
  text <- paste(readLines(here::here("submission", "main_text.md"),
                          warn = FALSE), collapse = "\n")
  n_missing_placeholders <- length(regmatches(text, gregexpr("\\[\\?MISSING:[^]]+\\]", text))[[1]])
  checks[["placeholders_filled"]] <- list(
    pass = n_missing_placeholders == 0,
    msg = sprintf("%d unfilled placeholders", n_missing_placeholders))

  # Word count under NCC limit (3000 main text — heuristic: count Sections 1–3)
  lines <- readLines(here::here("submission", "main_text.md"), warn = FALSE)
  start_idx <- grep("^## 1\\.", lines)[1]
  end_idx   <- grep("^## Methods", lines)[1] - 1
  if (!is.na(start_idx) && !is.na(end_idx)) {
    main_text <- paste(lines[start_idx:end_idx], collapse = " ")
    n_words <- length(strsplit(main_text, "\\s+")[[1]])
    checks[["word_count"]] <- list(
      pass = n_words <= 3500,
      msg = sprintf("main text %d words (NCC limit ≤3000; soft pass at ≤3500)", n_words))
  } else {
    checks[["word_count"]] <- list(pass = FALSE, msg = "could not delimit main text")
  }

  # External-review sign-off marker
  rb <- here::here("submission", "audit_trail", "external_review_signoff.md")
  checks[["external_review"]] <- list(
    pass = file.exists(rb),
    msg = if (file.exists(rb)) "external review sign-off present"
          else "external review sign-off missing — see EXTERNAL_REVIEW_BRIEF.md")

  # Zenodo DOI placeholder still present?
  if (file.exists(here::here("submission", "README.md"))) {
    rd <- paste(readLines(here::here("submission", "README.md")), collapse = "\n")
    checks[["zenodo_doi"]] <- list(
      pass = !grepl("\\[to be minted at submission\\]", rd, fixed = FALSE),
      msg = if (!grepl("\\[to be minted", rd))
              "Zenodo DOI updated"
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
```

---

## Task 3: Runbooks (for Gui)

### `submission/SUBMISSION_RUNBOOK.md`

Step-by-step process to take the locked draft through to NCC submission:

1. Christian shares `manuscript/draft.md` with Gui
2. Gui revises (lead-author edits) — directly in `manuscript/draft_template.md` so re-run preserves auto-injection
3. Internal coauthor review round
4. **External review gate** — see `EXTERNAL_REVIEW_BRIEF.md`
5. Re-run pipeline after any analysis changes; rebuild draft
6. Mint Zenodo DOI from public GitHub repo; update `submission/README.md`
7. Run `R -e 'source("R/build_submission_package.R"); build_submission_package()'`
8. Run `R -e 'source("R/check_submission_ready.R"); check_submission_ready()'`
9. All checks pass → submit via NCC manuscript tracking system
10. Tag `phase-8-submitted` after submission confirmation

### `submission/EXTERNAL_REVIEW_BRIEF.md`

Email template for soliciting external review from one trusted colleague before submission.

### `submission/RESPONSE_TO_REVIEWERS_TEMPLATE.md`

Skeleton for the inevitable revise-and-resubmit cycle.

---

## Task 4: Wire packager into `_targets.R` (optional auto-rebuild) and run

```r
source("R/build_submission_package.R")
source("R/check_submission_ready.R")

tar_target(
  submission_package,
  {
    # depend on key artefacts
    .deps <- list(manuscript_draft, figure_01, figure_02, figure_03, figure_04, figure_05)
    build_submission_package()
  },
  format = "file"
)
```

```bash
R --no-save -e 'targets::tar_make()'
R --no-save -e 'source("R/check_submission_ready.R"); check_submission_ready()'
```

---

## Task 5: Commit + final tag

```bash
git add R/build_submission_package.R R/check_submission_ready.R \
        submission/ _targets.R
git commit -m "feat: build submission package + pre-submission checks + runbooks"
git tag -a phase-8-submission-ready -m "Submission package built; awaiting external review + Zenodo DOI"
```

---

## Exit gate

- [ ] `submission/` directory exists with main_text, cover_letter, figures, supp tables, README
- [ ] `check_submission_ready()` shows all gates pass *except* `external_review` and `zenodo_doi` (both depend on external actions)
- [ ] Runbooks exist for Gui to follow
- [ ] `git tag` shows `phase-8-submission-ready`

After this gate: submission is gated only on (a) external colleague review, (b) Zenodo DOI mint, (c) Gui's lead-author revisions. The pipeline itself is complete.
