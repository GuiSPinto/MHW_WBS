library(here)
library(fs)

#' Assemble the submission package into submission/.
build_submission_package <- function(out_dir = here::here("submission")) {
  fs::dir_create(out_dir, recurse = TRUE)
  fs::dir_create(file.path(out_dir, "figures"))
  fs::dir_create(file.path(out_dir, "extended_data"))
  fs::dir_create(file.path(out_dir, "supplementary_tables"))
  fs::dir_create(file.path(out_dir, "audit_trail"))

  # main_text.md is frozen at build time, but its image links (copied verbatim from
  # draft.md as "../outputs/figures/main/<file>") resolve identically from submission/
  # and from manuscript/ - both are one level below the repo root. Left unrewritten,
  # a frozen package silently displays whatever is CURRENTLY in outputs/figures/main/
  # rather than the figures/ copy frozen alongside it, so a reviewer opening this
  # package after a later pipeline run sees the old frozen text next to new figures.
  # Rewrite the links to point at the local figures/ copy so the package is self-contained.
  draft_lines <- readLines(here::here("manuscript", "draft.md"))
  draft_lines <- gsub("\\]\\(\\.\\./outputs/figures/main/", "](figures/", draft_lines)
  writeLines(draft_lines, file.path(out_dir, "main_text.md"))
  fs::file_copy(here::here("manuscript", "cover_letter.md"),
                 file.path(out_dir, "cover_letter.md"), overwrite = TRUE)

  fig_files <- list.files(here::here("outputs", "figures", "main"),
                          pattern = "\\.(pdf|png)$", full.names = TRUE)
  for (f in fig_files) {
    fs::file_copy(f, file.path(out_dir, "figures", basename(f)), overwrite = TRUE)
  }

  supp_csvs <- c(
    "toe_results_primary.csv",
    "toe_results_recent.csv",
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

  fs::file_copy(here::here("outputs", "numbers.json"),
                 file.path(out_dir, "numbers.json"), overwrite = TRUE)

  reports <- list.files(here::here("outputs", "reports"),
                        pattern = "\\.md$", full.names = TRUE)
  for (r in reports) {
    fs::file_copy(r, file.path(out_dir, "extended_data", basename(r)), overwrite = TRUE)
  }

  fs::file_copy(here::here("docs", "2026-04-24-ncc-pipeline-design.md"),
                 file.path(out_dir, "audit_trail", "design_spec.md"),
                 overwrite = TRUE)
  plan_files <- list.files(here::here("docs", "plans"),
                           pattern = "\\.md$", full.names = TRUE)
  for (p in plan_files) {
    fs::file_copy(p, file.path(out_dir, "audit_trail", basename(p)), overwrite = TRUE)
  }

  readme <- c(
    "# NCC Submission Package",
    "",
    sprintf("**Built:** %s", format(Sys.time(), "%Y-%m-%d %H:%M:%S %Z")),
    "",
    "## Contents",
    "",
    "- `main_text.md` — manuscript main text (auto-injected numbers)",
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
