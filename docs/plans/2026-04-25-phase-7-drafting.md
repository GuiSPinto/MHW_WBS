# NCC Pipeline — Plan 7: Manuscript Drafting

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Produce `manuscript/draft.md` — a complete first draft of the NCC manuscript using locked numbers from `outputs/numbers.json`. Numbers injected via `{{num:key}}` placeholders so the draft auto-updates when the pipeline reruns. Single markdown file for Christian only; he hands to Gui later.

**Architecture:** Templated markdown with placeholder substitution. `R/inject_numbers.R` reads `outputs/numbers.json`, scans `manuscript/draft_template.md`, replaces `{{num:key}}` with formatted values, writes `manuscript/draft.md`. Section order follows brainstorm decision: Methods → Results → Figures → Discussion → Intro → Abstract → cover letter.

**Tech Stack:** R + base regex (no new packages).

**Spec covered:** Phases 4 + 5 of design spec.

**Working directory:** `/Users/christianmollmann/Documents/Papers/Gui/final_analyses/ncc_pipeline/`

**Depends on:** `phase-6-figures-lock` git tag.

---

## Task 1: Number injection helper

**Files:** `R/inject_numbers.R`, `tests/testthat/test-inject-numbers.R`

```r
library(jsonlite)

#' Format a number for injection. Heuristic:
#'  - integers stay integers
#'  - 1 < |x| < 100 → 2 decimal places
#'  - |x| < 1 → 3 decimal places
#'  - other → 1 decimal place
format_num <- function(x) {
  if (is.null(x) || is.na(x)) return("?")
  if (is.character(x) || is.logical(x)) return(as.character(x))
  if (is.integer(x) || (is.numeric(x) && x == as.integer(x) && abs(x) < 1e6)) {
    return(format(as.integer(x)))
  }
  if (abs(x) < 1) return(formatC(x, digits = 3, format = "f"))
  if (abs(x) < 100) return(formatC(x, digits = 2, format = "f"))
  formatC(x, digits = 1, format = "f")
}

#' Replace all {{num:key}} placeholders with formatted values from numbers.json.
#' Unknown keys are replaced with `[?MISSING:key]` and logged.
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
    message(sprintf("Injected %d unique placeholders. Missing keys: %s",
                    length(unique(matches)), paste(unique(missing), collapse = ", ")))
  }

  dir.create(dirname(out_path), recursive = TRUE, showWarnings = FALSE)
  writeLines(text, out_path)
  out_path
}
```

Tests cover: format_num branches; placeholder replacement; missing-key warning.

---

## Task 2: Write the manuscript template

**File:** `manuscript/draft_template.md`

Write the full ~3000-word NCC manuscript draft template following the structure of `paper_outline/paper_outline.md` but adapted to:
- The locked numbers (which differ from outline values for fingerprinting + probabilistic; see reports)
- Use `{{num:KEY}}` placeholders for every quantitative claim
- Use `[Fig X]` references for figures

Sections in order:
1. **Title**
2. **Authors / affiliations** (placeholder)
3. **Abstract** (~150 words)
4. **Introduction** (~600 words)
   - Marine heatwaves as global threat
   - Western Baltic as sentinel system
   - Attribution gap for semi-enclosed seas
   - Study objectives
5. **Results** (~1200 words across 5 subsections)
   - 2.1 Time of Emergence (cite numbers from `toe.primary.*`)
   - 2.2 Detection & Attribution / Fingerprinting (cite `fp.dlm_seasonal.*`)
   - 2.3 Probabilistic MHW risk shift (cite `probabilistic.*`, `mhw.*`)
   - 2.4 Event Attribution (cite `event_attribution.*`)
   - 2.5 Record-shattering Extremes (cite `eva.record_shattering.*`)
6. **Discussion** (~600 words)
   - Western Baltic as climate change hotspot
   - From shifted baselines to shattered records
   - Methodological note on D&A method choices
   - Ecological implications
   - Limitations
7. **Methods** (~800 words; cited as Methods section appended after main text per NCC format)
   - Data
   - Time of Emergence
   - Fingerprinting (DLM headline; TLS/OF as sensitivity)
   - Counterfactual
   - Probabilistic & MHW Attribution
   - Event Attribution
   - Extreme Value Analysis
   - Reproducibility
8. **Data and code availability** statement
9. **Author contributions** (CRediT)

---

## Task 3: Write cover letter

**File:** `manuscript/cover_letter.md`

Standard NCC cover letter template (single page):
- Editor address
- 1 paragraph: paper summary (one sentence each: question, finding, significance)
- 1 paragraph: why NCC (fit with journal scope, novelty)
- 1 paragraph: 4–6 suggested reviewers (placeholder names — Christian fills)
- 1 paragraph: confirm exclusivity, no prior submission, all authors approve
- Signature

---

## Task 4: Wire into _targets.R

```r
# Source:
source("R/inject_numbers.R")

# Append target:
tar_target(
  manuscript_draft,
  inject_numbers(
    template_path = here::here("manuscript", "draft_template.md"),
    numbers_path  = here::here("outputs", "numbers.json"),
    out_path      = here::here("manuscript", "draft.md")
  ),
  format = "file"
)
```

Run `tar_make()`, inspect `manuscript/draft.md`, fix any `[?MISSING:...]` placeholders by either:
- Adding the missing number to a `numbers_phase*` target, OR
- Rewriting the template to use a different existing key

Iterate until zero missing placeholders.

---

## Task 5: Commit + tag

```bash
git add R/inject_numbers.R tests/testthat/test-inject-numbers.R \
        manuscript/draft_template.md manuscript/cover_letter.md \
        manuscript/draft.md _targets.R
git commit -m "feat: write NCC manuscript draft (auto-injected numbers)"
git tag -a phase-7-draft-lock -m "Manuscript draft.md complete with auto-injected numbers"
```

---

## Exit gate

- [ ] `tar_make()` runs cleanly
- [ ] Tests pass
- [ ] `manuscript/draft.md` exists with zero `[?MISSING:...]` placeholders
- [ ] Word count of main text (excluding Methods + refs) is ≤ 3000
- [ ] Cover letter exists
- [ ] `git tag` shows `phase-7-draft-lock`

After this gate: Christian shares `manuscript/draft.md` with Gui (per spec §7); Gui takes lead-author revisions from there. Plan 8 covers external review + submission package (Gui-led).
