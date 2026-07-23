# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project

R-based `targets` pipeline for the *Nature Climate Change* submission **"Anthropogenic warming has driven marine heatwaves in the Western Baltic Sea beyond historical precedent"** (lead author Guilherme Pinto, senior author Christian Möllmann). The work is methodological lock-in, reproducibility infrastructure and writing — not new science. The five-layer attribution cascade (Time of Emergence → driver D&A via DLM → probabilistic risk shift → event attribution via GAM de-forcing → record-shattering classification) is the scientific spine; everything else (figures, manuscript, submission package) is auto-built from the same DAG.

## Common commands

```bash
# Restore R package versions from renv.lock (run once per fresh checkout)
R -e "renv::restore()"

# Run the full pipeline (idempotent; targets only re-runs invalidated nodes)
R -e "targets::tar_make()"

# Inspect the DAG visually
R -e "targets::tar_visnetwork()"

# Force re-run of a specific target and its dependents
R -e 'targets::tar_invalidate(eva_result); targets::tar_make()'

# Run all tests
R -e "testthat::test_dir('tests/testthat')"

# Run one test file
R -e "testthat::test_file('tests/testthat/test-toe.R')"
```

`tar_make()` typically takes ~30 s on an unchanged pipeline (just re-checks file hashes); a full rebuild from invalidated EVA + figures + manuscript injection is ~5 s. `targets` will skip everything that is up-to-date — no Makefiles, no manual orchestration.

## Architecture — what to read first

**Source of truth: `_targets.R`.** It defines the entire DAG as a list of `tar_target()` calls. Every output table, figure, report, and the manuscript itself is a target. To understand how anything is produced, find its `tar_target()` definition first; the function it calls lives in `R/`.

**`R/` is organised by pipeline layer, not by file size:**

- `R/00_data_prep.R`, `R/data_qc.R` — canonical input layer (read-only `data/raw/`, QC, provenance manifest)
- `R/seasonal_means.R`, `R/annual_means.R` — temporal aggregation
- `R/06_changepoint.R` — PELT + Bai–Perron consensus changepoints (justifies the 1950–1985 baseline)
- `R/01_toe.R` — Time of Emergence (LOWESS signal, 2σ envelope, 5-year persistence, block bootstrap)
- `R/02_fingerprinting.R`, `R/02_fingerprinting_seasonal.R` — annual & seasonal DLM (KFAS), TLS, optimal fingerprinting
- `R/02_counterfactual.R` — daily counterfactual via per-driver γ removal
- `R/03_probabilistic.R` — Stott-style PR/FAR with bootstrap CIs
- `R/03_mhw_detection.R`, `R/03_mhw_attribution.R` — Hobday hierarchical MHW detection, pre/post-ToE risk ratios
- `R/04_event_attribution.R` — GAM de-forcing on E₂ cumulative intensity
- `R/05_eva.R` — stationary + non-stationary GEV; co-headlines *both* record-shattering classifications (baseline-stationary = Gumbel tail, upper 95% CI of the 100-yr return level fitted to the pre-warming baseline; non-stationary = year-specific 100-yr level on the full series). Record-breaking = exceeds the baseline maximum; only complete post-baseline seasons are classified
- `R/fig_0X_*.R` — one ggplot/patchwork figure builder per main figure
- `R/render_*.R` — markdown reports under `outputs/reports/`
- `R/inject_numbers.R` — substitutes `{{num:key}}` and `{{table:csv|cols=..|digits=..}}` placeholders in a markdown template

`R/figures_theme.R` provides `ncc_theme()` and `save_ncc_figure()` and the `SERIES_LABELS` lookup; every figure script depends on it.

## Manuscript — critical workflow

**Never edit `manuscript/draft.md` directly.** It is overwritten on every `tar_make()` from `manuscript/draft_template.md` via the `manuscript_draft` target, which calls `inject_numbers()`. Edits to `draft.md` will silently disappear on the next pipeline run.

To change the manuscript:

1. Edit `manuscript/draft_template.md`. Use `{{num:dotted.key}}` placeholders for numerical results that should track the data, and `{{table:filename.csv|cols=a,b|digits=2|max_rows=20}}` placeholders for tables.
2. Run `R -e 'targets::tar_invalidate(manuscript_draft); targets::tar_make()'`. Injection prints `Injected N numbers + M tables. Missing num keys (...)` if anything is unresolved.
3. Inspect `manuscript/draft.md` to verify rendering.

`outputs/numbers.json` is the single source of truth for every number that appears in the manuscript. It is built incrementally by the `numbers_phase{2,3,4,5}` targets in `_targets.R`. To add a new number, write it via `update_numbers(list(key = value))` from inside the relevant phase target — do not hand-edit `numbers.json`.

Figures use a **two-element layout** in the template (image first, then a separate caption paragraph below) so the caption is visible in the rendered Markdown. The previous alt-text-only `![**Fig. N | Title.** ...](path.png)` pattern hides the caption in most renderers.

## Reproducibility lock

- R version is pinned via `renv` (see `renv.lock`).
- All methodological parameters live in `config/parameters.yml` (baselines, bootstrap counts, GAM smooth, GEV return periods, MHW thresholds, EVA classification mode, etc.). The pipeline reads them — do not hardcode parameter values inside `R/` functions.
- Series definitions (the four ICES-subdivision × depth combinations) live in `config/series.yml`.
- Random seed: `20260424` (see `config/parameters.yml`).
- `outputs/sessionInfo.txt` is regenerated automatically on every `tar_make()`.
- Authoritative input file paths (`SRC_TEMP`, `SRC_DRIVERS`) are pinned at the top of `_targets.R` to absolute paths under `final_analyses/consolidated_optimal_fingerprinting_temperature/`. Treat `data/raw/` as read-only.

## Phase-based development

`docs/2026-04-24-ncc-pipeline-design.md` is the original design spec; `docs/plans/2026-04-25-phase-{2..8}-*.md` document each phase's intended changes and the methodological decisions locked during brainstorm. When making non-trivial changes (e.g., switching the headline classification from non-stationary to baseline-stationary), update or add a phase plan rather than only changing code, so the rationale is preserved.

## Conventions

- Citations in the manuscript use `<sup>N</sup>` HTML superscript (not `^N^` markdown carets), because some renderers do not support the carets. The reference list in `draft_template.md` is hand-curated; keep its numbering aligned with first-occurrence in the body.
- Commit messages follow Conventional Commits (`feat:`, `docs:`, `fix(scope):`). Code-and-output checkpoints and manuscript-text changes are kept in separate commits so that a science change (re-running the pipeline) does not get tangled with prose edits.
