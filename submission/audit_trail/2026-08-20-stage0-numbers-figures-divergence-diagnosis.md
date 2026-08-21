# Stage 0 diagnosis — numbers/figures divergence

**Date:** 2026-08-20
**Branch:** `gui_review/review_fixes`
**Scope:** `HANDOFF_review_changes.md` Stage 0 only — diagnose the five text/table-vs-figure divergences the external reviewer reported, before touching anything else. No code or manuscript changes made in this pass.

**Bottom line: the divergence does not reproduce against the live manuscript, and the root cause is now confirmed, not just hypothesized.** Every live artifact — `outputs/numbers.json`, the Extended Data tables, `manuscript/draft.md`, and the standalone rendered `manuscript/draft.pdf` — agrees with what the reviewer attributed to *the figures*. None of the "text/table" values the reviewer quotes exist in the live manuscript. They DO exist, verbatim, in `submission/main_text.md` — the frozen pre-submission package, last built 2026-04-28 (commit `e4235ed`) and never rebuilt since. That package is almost certainly what the reviewer actually read.

**Confirmed mechanism (update — see `R/build_submission_package.R`):** `build_submission_package()` freezes `main_text.md` by copying `manuscript/draft.md` byte-for-byte, and separately copies the current `outputs/figures/main/*.png` into `submission/figures/`. But it never rewrote the image links inside the copied text — they're still `../outputs/figures/main/<file>.png`, and because `submission/` and `manuscript/` are both one level below the repo root, that relative path resolves identically from either location: straight back to the **live** `outputs/figures/main/` directory, never to the frozen `submission/figures/` copy sitting right next to the text. So a frozen submission package doesn't stay frozen — its embedded figures silently track whatever the live pipeline last produced, while its prose stays fixed at build time. Any figure/pipeline change after 2026-04-28 (the 2026-07-23 baseline/Fig.4/Fig.5 batch, and now this session's Stage 1 changes) is exactly the kind of change that would leak into that "frozen" package's rendered figures without touching its text — which is exactly the pattern the reviewer reported. I fixed the link-rewriting in `build_submission_package.R` (now points at `figures/<file>` instead) so a *future* frozen package stays genuinely frozen; I did **not** re-run `build_submission_package()`, since doing so would overwrite the frozen `submission/` snapshot that is now valuable as the actual pre-review artifact (used as the baseline for the new change-tracking document).

---

## What was checked

1. **Git history of figure scripts vs. `inject_numbers.R`/`numbers.json`** (Task 1).
   `R/fig_04_event_attribution.R`, `R/fig_05_record_shattering.R`, `outputs/numbers.json`, and the baseline-swap commit are all part of the *same* commit batch on 2026-07-23:
   - `db56e9e` feat(baseline): replace 1950-1980 conservative baseline with 1986-2010 recent
   - `78a728e` fix(fig4): floor counterfactual E2 at zero and redesign panels b-d
   - `906ca58` feat(fig5): make record-shattering EVA statistically defensible
   - `2cc8d1e` fix(numbers): add MHW range keys and a filtered record-shattering events table
   - Manuscript prose commits the same day: `d650d4e`, `8339bc4`, `8595865`, `747af6a` (the last literally titled *"fix stale risk-ratio range and Extended Data Table 5"*).

   There is no lag between the figure-generating code and the injection step at HEAD — they were changed together, and the manuscript prose was subsequently hand-updated in the same batch.

2. **File mtimes.** `outputs/numbers.json`, `outputs/tables/event_attribution_main.csv`, and `manuscript/draft.md` all carry the same mtime (2026-07-24 12:29), a few minutes after the figure PNGs (12:26–12:27) — i.e. numbers.json is *not* stale relative to the figures.

3. **Working-tree state.** `git status` showed ~26 modified output files plus `_targets.R` and all four raw data CSVs, uncommitted. Diffing `_targets.R` explained why: the committed `SRC_TEMP`/`SRC_DRIVERS` paths point at `/Users/christianmollmann/...` (macOS); the working copy repoints them to this machine's `C:/Users/ly60anep/...` path. `outputs/sessionInfo.txt` confirms the committed run was `R 4.5.3` on `aarch64-apple-darwin` (OpenBLAS), the working-tree run is `R 4.5.1` on Windows x64. So **Stage 0 Task 2 (re-run the full pipeline from clean outputs) has already been done** on this machine. Diffing the regenerated `numbers.json`/tables against the committed versions (`git diff -w`) shows differences only in the 12th–14th significant digit (cross-platform BLAS/optimizer noise, e.g. `2.9901401527639933` → `2.990140152763826`) — no structural or material change anywhere. The pipeline is fully reproducible.

4. **Diff of fresh numbers against `draft.md` / Extended Data / `draft.pdf`** (Task 3). Extracted text from the standalone `manuscript/draft.pdf` (untracked, mtime 2026-07-27 15:47 — three days *after* the last relevant commit) and compared every value in the reviewer's table against (a) `outputs/tables/*.csv`, (b) `manuscript/draft.md`, (c) `draft.pdf`'s own Extended Data Tables 2 and 3.

## Diff table: reviewer's report vs. current repo state

| Quantity | Reviewer: "text/ED" | Reviewer: "figure" | **Current repo (table + draft.md + draft.pdf, all three agree)** |
|---|---|---|---|
| Event-scale PR, SD22 bottom @ E2=150 | 4.20 (FAR 0.762) | ≈15 (FAR 0.93) | **15.00 (FAR 0.933)** — matches "figure" column exactly |
| Event-scale PR, other three series | 1.77 / 1.77 / 1.62 | ≈2.1 / 3.4 / 1.85 | **2.14 / 3.40 / 1.86** — matches "figure" column exactly |
| Pre/post MHW event-rate ratio | 1.38–2.21 | ≈3.2–4.3 | **3.24–4.32** — matches "figure" column exactly |
| Record-shattering count | 60 | 33 | **33** — matches "figure" column exactly, stated three times in `draft.md`/`draft.pdf` |
| Mean duration increase | 208.8% | — | **174.2%** (abstract and Results); 208.8% does not appear anywhere in `draft.md` or `draft.pdf` |

In every row, the value currently in the manuscript text, the Extended Data table, and the standalone PDF is the one the reviewer attributed to the *figure* — not a new fourth value. There is no live divergence to fix by re-running injection; injection (or hand-editing, see below) already happened.

## Root cause (confirmed)

`submission/main_text.md`, `submission/numbers.json` and `submission/supplementary_tables/` are a **frozen pre-submission review package**, built by `R/build_submission_package.R` and last built on 2026-04-28 (commit `e4235ed`) — see `submission/EXTERNAL_REVIEW_BRIEF.md`, the cover email template for exactly this kind of colleague review. `submission/main_text.md` contains, verbatim, every "text/table" value the reviewer quoted as anomalous: `sd22_bottom | 11 | 10 | 2 | 4.20 | ... | 0.76 |`, `sd22_surface/sd24_surface | ... | 1.77 |`, `sd24_bottom | ... | 1.62 |`, "Three baselines tested: 1950–1985 (primary...), 1950–1980 (conservative), 1961–1990 (WMO standard)", and the old non-stationary-only record-shattering framing. This is not a coincidence — it is almost certainly the exact document the reviewer read.

The mechanism, found in `R/build_submission_package.R`: it freezes `main_text.md` by copying `manuscript/draft.md` byte-for-byte, and separately copies the *current* `outputs/figures/main/*.png` into a sibling `submission/figures/`. But it never rewrites the image links inside the copied text — they stay `../outputs/figures/main/<file>.png`. Because `submission/` and `manuscript/` are both one level below the repo root, that relative path resolves identically from either location, straight back to the **live** output directory — never to the frozen `submission/figures/` copy sitting right next to the text. So the "frozen" package doesn't actually stay frozen: its embedded figures silently track whatever the live pipeline most recently produced, while its prose stays fixed at build time. Every pipeline/figure change after 2026-04-28 — the 2026-07-23 baseline/Fig. 4/Fig. 5 batch, and now this session's Stage 1 changes — leaks into that package's rendered figures without touching its text. That is exactly "figures regenerated from an updated pipeline while injection was not re-run" (the HANDOFF's own leading hypothesis), just located in the submission packager rather than in `inject_numbers.R`.

I fixed the link-rewriting in `R/build_submission_package.R` (image links now point at `figures/<file>`, the local frozen copy) so a *future* rebuild of the submission package stays genuinely frozen. I deliberately did **not** re-run `build_submission_package()` — that would overwrite the existing frozen `submission/` snapshot, which is now valuable as the actual pre-review artifact and is the baseline for the new `submission/CHANGES_SINCE_PRE_SUBMISSION_REVIEW.md` change-tracking document.

Separately, the 2026-07-23 commits updated the analysis code, regenerated `numbers.json`/tables, and updated `manuscript/draft_template.md`'s prose to match — so the *live* manuscript has been internally consistent since then; only the abandoned frozen `submission/` snapshot lagged. Worth flagging: the same 2026-07-23 batch also resolved Stage 1's "Problem A" text-side complaint (undocumented baseline swap) before this session started; Stage 1 (this session) has since gone further and restored the missing 1950–1980 baseline and redesigned Fig. 1d.

## Resolved — no longer open

Per your direction, Stage 0 is closed and Stage 1 is complete (see the Stage 1 summary in chat / `submission/CHANGES_SINCE_PRE_SUBMISSION_REVIEW.md`). The one remaining recommendation: when you're ready to send a revised package for another round of colleague or reviewer review, re-run `build_submission_package()` (now fixed) rather than hand-assembling anything, and consider adding the CI/`make` guard from the original Stage 0 Task 5 so a stale submission package can't happen again.
