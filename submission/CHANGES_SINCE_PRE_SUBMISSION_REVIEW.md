# Changes since the pre-submission review

**Purpose:** a running log of every substantive change to the manuscript (text, figures, tables, numbers) made while working through `HANDOFF_review_changes.md`, tracked against the package the external reviewer actually read.

**Baseline ("pre-review"):** `submission/main_text.md` + `submission/numbers.json` + `submission/supplementary_tables/` — the frozen package built by `build_submission_package()`, last generated **2026-04-28** at commit `e4235ed`. Confirmed to match the reviewer's report verbatim (see `submission/audit_trail/2026-08-20-stage0-numbers-figures-divergence-diagnosis.md` for how this was established, including a packaging bug that let this frozen text drift apart from its own figures).

**Current ("this revision"):** `manuscript/draft.md` (mechanically regenerated from `manuscript/draft_template.md` + `outputs/numbers.json` on every `tar_make()`), on branch `gui_review/review_fixes`.

**How to update this document:** after each stage/change lands and the pipeline has been re-run, add a new entry below. Quote the pre-review wording/value once (it won't change), and update the "current" column/line each time it moves. Don't delete superseded "current" values — strike them or add a dated new line, so this stays a log, not just a snapshot.

---

## Stage 0 — Numbers/figures divergence (diagnosis only, no manuscript edit)

No manuscript changes in this stage — it explained *why* the reviewer's copy disagreed with the live pipeline. Root cause: `build_submission_package()` froze `main_text.md`'s prose but not its embedded figure links, which kept resolving to the live `outputs/figures/main/` directory. Fixed in `R/build_submission_package.R` (image links now point at the frozen local `figures/` copy) so the next rebuild of the submission package stays genuinely frozen.

| Quantity | Pre-review (`submission/main_text.md`) | Current (`manuscript/draft.md`) |
|---|---|---|
| Event-scale PR, SD22 bottom @ E2=150 | PR = 4.20, FAR = 0.76 (supplementary table) | PR = 15.00, FAR = 0.933 |
| Event-scale PR, other three series | 1.77 / 1.77 / 1.62 | 2.14 / 3.40 / 1.86 |
| Pre/post MHW event-rate ratio (text) | "risk ratios 1.89 to 2.21" | "risk ratios 3.24 to 4.32" |
| Record-shattering count (headline) | 1 event (non-stationary only, no stationary co-headline) | 33 (stationary) / 4 (non-stationary), reported as co-headlines |
| Mean duration increase | "74.87 to 208.8%" | "22.31 to 174.2%" |
| ToE baseline set | 1950–1985 primary, **1950–1980 conservative**, 1961–1990 WMO | 1950–1985 primary, 1961–1990 WMO, **1986–2010 recent** (conservative silently dropped) |

The last row is the actual pre-existing regression the reviewer caught: between the pre-review package (April) and the state this session started from (August), the 1950–1980 conservative baseline had been dropped from the codebase entirely and replaced by 1986–2010, without any text update explaining the swap. Stage 1 (below) restores it.

---

## Stage 1 — Baseline restructuring (ToE / Fig. 1)

| Location | Pre-review (`submission/main_text.md`) | Current (`manuscript/draft.md`) | Why |
|---|---|---|---|
| Methods, ToE baselines | "Three baselines tested: 1950–1985 (primary...), 1950–1980 (conservative), 1961–1990 (WMO standard)." | Same three pre-warming baselines restored, **plus**: 1986–2010 explicitly excluded as a ToE reference (postdates the 1988 regime shift, contains dates it would be used to detect), relocated to the MHW climatology + a new shifting-baseline diagnostic; μ/σ decoupling method added; baseline-length sensitivity (36/30/20 yr) added. | Restores the dropped conservative baseline (regression noted in Stage 0) and fixes the underlying methodological problem the interim 1986–2010 swap introduced (reviewer Problem B) rather than just re-documenting it. |
| Results, ToE robustness sentence | "Our sensitivity analysis across three baselines confirms that ToE timing is robust to baseline choice (Fig. 1d)." | Rewritten: robust across the three *pre-warming* baselines (median shift 0 and 1 yr); reports the end-year sweep's non-monotonic emergence pattern (14/16 → 15/16 → 13/16); reports the μ/σ-decoupling result (σ changes by 0.82–1.60×, ToE year shifts for 10/16 combos); reports the length-sensitivity result (14/14/15 of 16 emerged at 36/30/20 yr). | Old sentence was a bare robustness claim with no quantification; new version is falsifiable and matches what the new analyses actually show. |
| Fig. 1d | Three discrete baseline columns (1950–1985, 1986–2010, 1961–1990), one jittered point per emerged series–season. | Continuous sweep of the baseline end-year (1975–1995, 1-yr steps, start fixed at 1950), one line per series–season, annotated with n-emerged at the sweep's extremes. | Reviewer Task 5: three arbitrary points hid the shape of the sensitivity; the continuous version shows it directly, including the non-monotonic dip/rise around the regime shift. |
| Extended Data | 5 tables | +2: **Table 6** (σ per series/season across all 6 baseline windows) and **Table 7** (shifting-baseline diagnostic: primary vs. recent mean/σ, quantifying how far the reference frame has moved). | Reviewer Task 4 and the "relocate, don't delete" instruction for the recent-window comparison. |
| `outputs/tables/` | `toe_results_primary.csv`, `toe_results_recent.csv`, `toe_results_wmo.csv` | + `toe_results_conservative.csv`, `toe_length_sensitivity.csv`, `toe_musigma_sensitivity.csv`, `toe_endyear_sweep.csv`, `sigma_by_window.csv`, `shifting_baseline_diagnostic.csv` | New analyses backing the above. |

**Notable finding produced by this stage (not just a fix):** σ increases materially in the 1986–2010 window relative to 1950–1985 for the two *surface* series (e.g. SD24 surface JJA: 0.75 → 1.02) but stays roughly flat for the two *bottom* series — i.e. the "shifted reference frame" problem is depth-dependent. This is now reported in Extended Data Table 7/6 rather than being invisible.

---

## Stage 2, Phase A — ToE permanence (2.1, Critical)

| Location | Pre-review (`submission/main_text.md`) | Current (`manuscript/draft.md`) | Why |
|---|---|---|---|
| Results, ToE paragraph | "detected permanent emergence of the forced warming signal in 14 of 16..." (blanket claim) | "detected emergence... in 14 of 16... We distinguish *permanent* emergence... 10 of the 14 emerged combinations are permanently emerged... while 4 (sd22_surface MAM, sd22_bottom DJF, sd22_bottom JJA, sd24_surface MAM) re-submerge at least once... first sustained emergence." | `R/01_toe.R::detect_toe()` only checks for the first 5-yr exceedance run and never checks what happens after; it permits later re-submergence. Added `check_permanence()`, threaded a `permanent` column through `run_toe_one`/`run_toe_all`. Confirms the reviewer's specific example: **SD22 bottom JJA (Fig. 1b) is one of the 4 non-permanent combinations** — the figure was showing a real re-submergence, not a display artefact. |
| Abstract | "has permanently emerged... in 14 of 16..." | "has emerged... in 14 of 16... (remaining permanently above threshold thereafter in 10 of these)" | Same fix, softened for the compressed abstract claim. |
| Discussion | "has permanently emerged in nearly all series-season combinations (14 of 16)" | "has emerged in nearly all series-season combinations (14 of 16, of which 10 remain permanently above threshold)" | Same. |
| Methods | No permanence convention stated | New sentence defining "permanent" vs. "first sustained emergence" and when each applies | Documents the convention so the distinction isn't just asserted in Results. |
| Table 1 | `series_id, season, toe_year, ci_lower, ci_upper, snr` | + `permanent` column (TRUE/FALSE per combination) | Reviewer Task: "add a `permanent` flag per series–season... and report the count" — now visible directly in the table, not just prose. |
| `tests/testthat/test-toe.R` | — | +4 tests for `check_permanence()` and the new `permanent` field on `run_toe_one()` | |

---

## Stage 2, Phase B — GAM endpoint flexibility (2.5, "most important robustness check") + Fig. 2d counterfactual range (2.6)

| Location | Pre-review (`submission/main_text.md`) | Current (`manuscript/draft.md`) | Why |
|---|---|---|---|
| Results, event-scale attribution | PR = 15 (Fig. 4d) reported with no endpoint-flexibility diagnostic | + "from a GAM smooth with 5.72 effective degrees of freedom (of a maximum of 7 for k=8)"; + sensitivity paragraph: PR unchanged (=15) under k=4, k=6, and a monotone isotonic trend, but collapses to 1.36 under a strictly linear trend | Reviewer 2.5: the GAM trend defines the counterfactual, which defines the headline PR — this is the paper's most important robustness check. **Finding: the headline PR=15 is NOT a k=8-endpoint-overfitting artefact** — it is robust across every trend specification tested except a literal straight line, which the data reject. This is a stronger, more defensible result than what existed before (an unstated k=8 with no check at all). |
| Extended Data | 5 tables (pre-review) | + **Table 8**: PR/FAR/edf per series under 5 trend specifications (gam k=4/6/8, linear, monotone) | New sensitivity table backing the above. |
| Fig. 2d | ±1 s.d. ribbon across the 4 series (visibly dips below zero, per reviewer) | Across-series min-max ribbon (respects the zero floor for a day-count) | Reviewer 2.6. Fig. 4a's counterfactual flooring was already correctly implemented and documented pre-session (confirmed in Stage 0 audit) — only Fig. 2d needed this fix. |
| `outputs/tables/` | — | + `event_attribution_gam_sensitivity.csv` | |
| `R/04_event_attribution.R` | `gam_deforce()` only | + `gam_deforce_variant()` (gam/linear/monotone), `run_gam_sensitivity_all()`; `gam_deforce()` now reports smooth-only EDF as an attribute | |
| `R/fig_02_fingerprinting.R` | `cf_summary` computed `sd()` | now computes `min()`/`max()` | |
| Tests | — | +7 tests (`test-event-attribution.R`) for EDF reporting and the 3 trend variants | |

---

## Stage 2, Phase C — Bootstrap autocorrelation (2.2)

| Location | Pre-review (`submission/main_text.md`) | Current (`manuscript/draft.md`) | Why |
|---|---|---|---|
| Results, MHW risk shift | PR range only, no CI quoted in text ("obtained probability ratios of 1.69 to 2.20 and FAR values...") | + "(90% block-bootstrap CI 1.20 to 3.00 across series, decorrelation block lengths 31 to 90 days; Methods)" | Reviewer 2.2: Methods claimed "independent resampling of reference and current daily values," but daily sea temperature is strongly autocorrelated — the old CIs (visible in Fig. 3a's error bars, ~±0.10-0.15) were implausibly tight. Point estimates (PR = 1.69-2.20) are unchanged; **CI width roughly quadrupled to sextupled** (e.g. sd22_bottom: point PR = 2.20, new CI 1.55-3.00, block length ref/cur = 44/89 days). |
| Methods | "bootstrap (n=10,000) that resamples the reference and current daily values independently" | Block bootstrap; block length estimated per series/period from the deseasonalized-anomaly ACF (1/e decorrelation timescale); documents that bottom-water series decorrelate slower (consistent with stratification-buffered thermal persistence) and that one series-period (SD24 bottom, current) hit the 90-day search cap, reported as a floor not a point estimate. | Also fixed a subtlety caught during implementation: computing the ACF on *raw* daily temperature (rather than the deseasonalized anomaly) would conflate genuine synoptic persistence with the trivial correlation induced by the annual cycle itself, inflating every series to the search cap uninformatively — deseasonalizing first was necessary for the block-length estimate to mean anything. |
| Extended Data | — | + **Table 9**: per-series PR, block-bootstrap CI, and block lengths | |
| `R/03_probabilistic.R` | plain `sample()` bootstrap | + `deseasonalize()`, `decorrelation_block_length()`, `block_resample()`; `compute_pr_far_one()` now block-bootstraps | |
| Tests | 2 tests | +4 tests (`decorrelation_block_length` on white noise vs. AR(1), `block_resample`, CI-width comparison on synthetic autocorrelated data) | |

---

## Stage 2, Phase D — GEV shape stability (2.3) + AIC/LRT investigation (2.4)

**Headline number changed by a real bug fix, not a methodological choice — read this one carefully.**

While implementing the profile-likelihood CI the reviewer asked for (2.3), I found that `classify_record_shattering()`'s existing "classify against the upper 95% CI, not the point estimate" logic called `extRemes::ci(...)`, but **`ci` is not exported from the `extRemes` namespace** (it's a generic that lives in `distillery`, `extRemes` only supplies the `ci.fevd` method). Every call had been silently erroring and falling back — via the function's own `tryCatch` — to `rl_rs_bound <- rl_rs_point`, i.e. **the point estimate**, since this classification logic was first written. `config/parameters.yml`'s `rs_classify_bound: "upper_ci"` and the manuscript's own Methods text ("...against the upper 95% confidence limit...") had therefore never actually been in effect for the reported headline count.

Fixed by using the unqualified `ci()` (works once `distillery` is loaded, which `library(extRemes)` does transitively) and trying profile-likelihood first per the reviewer's ask, falling back to the normal approximation. Recomputing against the now-correctly-applied upper CI bound:

| Quantity | Pre-review / pre-fix (point estimate, mislabeled as upper-CI) | Post-fix (actual upper-CI bound) |
|---|---|---|
| Record-shattering count (stationary, headline) | 33 (this session, pre-fix) / 60 (original pre-review number, different EVA design entirely) | **10** |
| Non-stationary co-headline count | 4 (unaffected — that code path never called `ci()`) | 4 (unchanged) |

The co-headline pair (10 vs. 4) is now much better internally reconciled than it was (33 vs. 4, an 8× gap a careful reviewer would rightly distrust). As a transparency check the reviewer explicitly asked for, I also report the count against the point estimate alone (34, Extended Data Table 10) — confirms the drop to 10 is a real effect of the CI bound, not a coding accident in the opposite direction.

**A second, related bug also found and fixed while verifying this: `figure_02`/`03`/`04`/`05` in `_targets.R` had the same missing-explicit-dependency gap Stage 1 fixed for `figure_01`** — `build_fig_0X()` reads its input CSVs by path rather than as tracked target arguments, so `targets` never rebuilt them when the underlying tables changed. Concretely, **Fig. 3a's error bars were still showing the old, pre-Phase-C tight IID-bootstrap CIs** even after the text and tables had already been fixed in Phase C, and Fig. 5 was still showing the pre-fix 33-event classification. Fixed by adding the same explicit `.deps` list to all four figure targets. **This is the exact failure mode Stage 0 diagnosed in the frozen `submission/` package** — a figure silently going stale relative to its own numbers — just found live, inside the pipeline itself, rather than only in the abandoned packaging script.

| Location | Pre-review (`submission/main_text.md`) | Current (`manuscript/draft.md`) | Why |
|---|---|---|---|
| Abstract, Results, Discussion | "record-shattering" count = 60 (pre-review) | **10** (see bug-fix note above) | |
| Results | ξ (shape parameter) never reported | ξ per series-season (Extended Data Table 10): range −0.389 to 0.050 (14/16 negative — physically sensible bounded tails), pooled-per-series range −0.218 to −0.039 (narrower, supporting "mostly small-sample noise" over "genuine seasonal difference") | Reviewer 2.3. |
| Results | "significantly improved fit" (non-stationary GEV) | "a statistically detectable location trend", with AIC agreeing in 16/16 (ΔAIC −41.1 to −6.1) | Reviewer 2.4. **SUPERSEDED — see "AIC sign-error correction" below.** The first Stage 2 pass reported "AIC prefers the stationary model in 16/16 despite LRT *P* < 0.05" and attributed it to small-sample LRT behaviour; that was a sign error in the AIC formula, not a statistical property. |
| Fig. 3d / Fig. 3a captions | No extrapolation caveat; claimed independent-day CIs (stale after Phase C) | Return periods beyond each fit's number of annual maxima flagged as extrapolations (64 of the return-level estimates across all fits); Fig. 3a caption corrected to describe the block bootstrap | |
| Fig. 5b caption | No AIC caveat | Describes the ΔAIC fill (negative = favours non-stationary) and states AIC and the LRT agree in 16/16 (superseded the original "disagreement" wording; see correction below) | |
| Extended Data | 5 tables (pre-review), 9 (pre-Phase-D) | + **Table 10**: ξ + CI + method + pooled-ξ comparison per series-season; **Table 4** extended with convergence codes and restart-improvement counts | |
| `outputs/tables/` | — | + `eva_shape_summary.csv`, `eva_pooled_shape.csv` | |
| `R/05_eva.R` | — | + `gev_shape_ci()`, `fit_gev_pooled_shape()`; `fit_gev_stationary()` now attaches shape/CI/extrapolation info; `fit_gev_nonstationary()` now restarts from 5 jittered starting values and reports convergence codes; `classify_record_shattering()`'s CI bug fixed | |
| `_targets.R` | — | `figure_02`/`03`/`04`/`05` now have explicit `.deps` (see bug-fix note) | |
| Tests | 6 assertions | +15 assertions (`test-eva.R`): shape CI extraction, pooled-shape fit, convergence/restart reporting, and a regression test asserting the upper-CI bound is strictly ≥ the point estimate with a real CI method recorded (guards against the exact bug just fixed recurring silently) | |

---

## Stage 2, Phase E — Counterfactual γ handling (2.7)

| Location | Pre-review (`submission/main_text.md`) | Current (`manuscript/draft.md`) | Why |
|---|---|---|---|
| Methods | *T*~cf~ used a single series-wide median-across-seasons γ per driver, applied to every calendar day | *T*~cf~ now uses the (series × season × driver) γ applied only to the days of that season | Reviewer 2.7: for sd24_bottom, GMST γ spans 0.878–2.446 across seasons (~3×) — a median obscures that the forcing is itself seasonal. |
| Results | Attributable MHW days reported with no sensitivity comparison | + comparison against (i) the original median-γ construction and (ii) a variant zeroing undetected (series×season×driver) combinations (e.g. sd22_bottom AMO, 0/4 detected seasons) — season-specific is 0.18–13.8% *lower* than median-γ, detected-only a further 5.1–17.6% lower again; **both refinements make the attributable-burden estimate more conservative, not larger** | Reviewer 2.7's two asks, done together; reported honestly even though the effect shrinks the headline number. |
| Results | Implicitly described attributable burden as rising every decade | Corrected: rises decade-on-decade for 3 of 4 series; **SD22 bottom dips 2000s→2010s under both the season-specific and the original median-γ construction alike** — tested the reviewer's own hypothesis that season-specific γ might explain this dip (Fig. 2c); **it does not** — the dip is unrelated to the γ-handling choice and remains unexplained. Reported as a negative result rather than silently dropped. | |
| Extended Data | — | + **Table 11**: post-2010 attributable MHW days per series under all three constructions | |
| `outputs/tables/` | — | + `counterfactual_summary_median_gamma.csv`, `counterfactual_summary_detected_only.csv`, `counterfactual_comparison.csv` | |
| `R/02_counterfactual.R` | `build_counterfactual()` (scalar γ) only | + `month_to_season()`, `build_counterfactual_seasonal()` (per-season γ); old function kept for the sensitivity comparison | |
| `_targets.R` | — | + `cf_gammas_seasonal`, `cf_gammas_seasonal_detected_only`, `counterfactual_summary_median_gamma`, `counterfactual_summary_detected_only`, `counterfactual_comparison` targets | |
| Tests | 3 assertions | +2 (`test-counterfactual.R`): season assignment, season-specific gamma applied correctly per day | |

---

## Stage 2, Phase F — Lag selection sensitivity (2.8) + DLM identifiability (2.9)

**Two uncomfortable but important findings surfaced here — reported honestly rather than smoothed over.**

1. **Most NAO/AMO "detections" do not survive a fixed, physically motivated lag.** The headline uses the RMSE-minimising lag from a grid (NAO 0–2 yr, AMO 0–5 yr — 48 candidate fits). Refitting at a fixed lag (NAO 1 yr, AMO 3 yr) instead: detections drop from 7/32 to 3/32 (series×season×driver combinations). This is exactly what the reviewer's concern predicted ("data-adaptive selection with no correction inflates γ and detection rates") — confirmed, not refuted.
2. **The AMO fingerprint's negative sign is not robust to the DLM's latent-level specification.** Refitting the annual DLM with no random-walk level at all flips the sign of γ_AMO in all 4 series (and 4 of 12 series×driver combinations overall). The identification between the latent level and a slowly-evolving driver is genuinely fragile for AMO, less so for GMST/NAO. Separately, fixing Q/H (rather than letting it be ML-estimated) across a five-order-of-magnitude grid moves γ by up to 0.93 within a single combination (sd22_bottom/GMST) — the level/driver split is not tightly pinned down by the data for that combination.

| Location | Pre-review (`submission/main_text.md`) | Current (`manuscript/draft.md`) | Why |
|---|---|---|---|
| Methods | `Q=0` on the regression coefficient stated with no justification; lag chosen by RMSE search with no mention of selection-bias risk | `Q=0` framed explicitly as a deliberate conservative choice; Q/H reported per fit; no-level and fixed-Q/H-grid sensitivities added; fixed-lag sensitivity (NAO 1 yr, AMO 3 yr) added alongside the searched-lag headline | Reviewer 2.8, 2.9. |
| Results | No mention of lag- or Q/R-sensitivity | + both findings above, reported with the actual numbers (7/32 → 3/32 detections; AMO sign flip 4/4; Q/H range 1.5×10⁻⁹–1.06) | |
| Extended Data | 10 tables (pre-Phase-F) | + **Table 12** (fixed-lag NAO/AMO fits per series×season), **Table 13** (Q/H per fit, no-level γ, fixed-Q/H-grid γ) | |
| `outputs/tables/` | — | + `fingerprinting_dlm_seasonal_fixed_lag.csv`, `fingerprinting_dlm_qr_summary.csv`, `fingerprinting_dlm_qr_grid.csv` | |
| `R/02_fingerprinting.R` | `dlm_one_driver()` discarded Q/H | + reports `q_level`/`h_obs`/`q_over_h`; + `dlm_one_driver_no_level()`, `dlm_one_driver_fixed_qr()`, `run_dlm_qr_sensitivity_all()` | |
| `R/02_fingerprinting_seasonal.R` | — | + `run_dlm_seasonal_fixed_lag()`; `fit_dlm_with_lag_search()` now also returns `q_level`/`h_obs`/`q_over_h` for the winning lag | |
| Tests | 4 + 3 assertions | +4 (`test-fingerprinting.R`: Q/H reporting, no-level fit, fixed-Q/H-grid fit, summary wrapper) +1 (`test-fingerprinting-seasonal.R`: fixed-lag wrapper) | |

Note on presentation: the raw ratio of headline-to-sensitivity γ is not a meaningful summary where the sign flips (division by a near-zero or sign-changing denominator) — reported sign-flip counts and within-combination ranges instead of a ratio range, after catching that the naive ratio calculation produced a nonsensical `-1.52 to 56.17`-style range during drafting.

---

## Stage 2, Phase G — Duration statistics (2.10)

| Location | Pre-review (`submission/main_text.md`) | Current (`manuscript/draft.md`) | Why |
|---|---|---|---|
| Results | "Mean MHW duration has increased by 74.87 to 208.8%" (pre-review) / 22.31–174.2% (this session, pre-Phase-G) — mean only | + "we also report the median change, 29.17 to 220.8% (Extended Data Table 2), which is more robust to that skew than the mean" | Reviewer 2.10: duration is right-skewed and dominated by a few long events; mean alone is unstable between runs. Note the median range is *not* uniformly narrower than the mean range here — that's a real property of this data (different series have different skew), not an error; the median is still the more robust *per-series* statistic. |
| Extended Data Table 2 | mean duration pre/post/change only | + median duration pre/post/change, + IQR pre/post | |
| `R/03_mhw_attribution.R` | `mhw_pre_post_toe()`/`run_mhw_attribution_all()` computed mean duration only | + median, Q25/Q75, IQR, median-change-% | |
| Tests | 3 assertions | +2 (median/IQR correctly summarizes a right-skewed synthetic sample; `run_mhw_attribution_all` surfaces all new fields) | |

---

## Stage 2 complete

All 10 sub-tasks (2.1–2.10) done across phases A–G. Summary of what changed a **headline number** (as opposed to adding a sensitivity/caveat around an unchanged headline):
- **Record-shattering count: 33 → 10** (Phase D) — a real bug fix (`extRemes::ci()` doesn't exist; classification had silently used the point estimate instead of the upper CI since it was written), not a methodological choice. Strengthens the paper (10 vs. 4 non-stationary co-headline is far better reconciled than 33 vs. 4).
- **Fig. 3a/Fig. 5 were stale relative to their own underlying tables** (Phase D) — `figure_02`–`05` had the same missing-dependency gap Stage 1 fixed for `figure_01`; fixed for all four.
- Everything else (ToE permanence framing, GAM endpoint robustness, bootstrap CI widening, GEV shape/AIC-LRT reporting, counterfactual γ handling, lag/DLM identifiability, duration median) added honest sensitivities and caveats around headline numbers that were otherwise unchanged or only modestly revised — as expected going in.

Stage 4 (text corrections) follows below — the last stage in `HANDOFF_review_changes.md`.

---

## Stage 4 — Text changes (final stage)

**One item could not be completed and needs your input, not mine:** the reviewer's "Critical" data-provenance item asks for the model/reanalysis product name, version, forcing period and known biases behind the 75-year depth-resolved temperature series. I searched the entire repo (code, docs, `data_provenance.csv`) and found no product name anywhere — `data_provenance.csv` is a file-inventory audit (paths/sizes/timestamps of a personal working-directory tree), not a data citation. I will not fabricate a model name. Left an explicit `[... TBD ...]` placeholder in the Methods "Data" section (matching the document's existing TBD convention for the acknowledgements/data-availability sections) explaining exactly what's missing and why. **You'll need to supply this.**

Everything else, checked against current text (several items were already partially addressed by earlier stages and needed reconciling rather than fresh work):

| Item | Pre-review / pre-Stage-4 | Current | Why |
|---|---|---|---|
| "Coherent multi-driver forcing from GMST, NAO and AMO" (abstract) | Implied uniform detection across all three drivers | "GMST... in all 16... NAO and AMO fingerprints are markedly weaker and less consistent, detected in only 5 and 2 of 16... concentrated in particular series rather than uniform across all four" | Matches the actual detection hierarchy (GMST 16/16, NAO 5/16, AMO 2/16) confirmed against `fingerprinting_dlm_seasonal_summary.csv`. |
| "NAO detected in multiple seasons across all four series" (Results) | As stated — factually wrong: sd22_bottom has 0/4 NAO seasons detected | Corrected to name the actual pattern: concentrated in SD22 surface (3/4) and winter elsewhere, 0/4 in SD22 bottom | Verified directly against `fingerprinting_dlm_seasonal.csv`. |
| "Robust to the choice of intensity threshold" (Results + abstract) | Blanket robustness claim | Split into direction/detectability (robust — CI excludes 1 at every threshold 60–200) vs. magnitude (not robust — PR 2.7→15 with a step at 130–140); explains why 150 was chosen (pre-registered in `config/parameters.yml` before the sensitivity grid was run, not tuned to it) | Reviewer's own request, verified against `event_attribution_grid.csv`'s CI columns (not just the point estimate). |
| "ToE timing is robust to baseline choice" | (Already rewritten in Stage 1 with quantified spread) | No further change needed | Confirmed already resolved. |
| "33 recent seasonal extremes" (abstract) / "majority... post-2010" (Results) | Whole-record count described as "recent"; "majority" post-2010 | Abstract: "10 seasonal extremes over the 75-year record (5 of them since 2010)". Results: "5 of them since 2010 — a disproportionate share... though not the numerical majority" | With the corrected count (10, from Phase D's bug fix) exactly half are post-2010 — "majority" is no longer numerically true and needed re-checking, not just updating. |
| "Century-scale return level" / "upper bound of the pre-warming return level" (abstract) | Reviewer flagged: Fig. 5c uses 1,000-yr; no upper bound was actually computed | Confirmed already consistent: `config/parameters.yml`'s `rs_return_period: 100` (century-scale) is what Fig. 5c/the classification actually use, and the upper-CI bound is now genuinely computed (Phase D) | No change needed — both reviewer complaints were already resolved by earlier stages; re-verified rather than assumed. |
| Counterfactual divergence "from the late 1990s onward" (Results) | As stated | "separates... from around 1988–1990 onward — coinciding with the 1988 Great Baltic Regime Shift — and becomes consistently and increasingly elevated from the mid-1990s" | Checked the actual year-by-year observed-minus-counterfactual series: persistent positive divergence begins 1988–1991, not the late 1990s. |
| "Earliest emergence occurs in SD22" (Results) | Two SD22 combinations named at 2005 | "a three-way tie across both series" — added SD24 surface MAM (also 2005) — "so earliest emergence is not unique to SD22" | Verified against `toe_results_primary.csv`: three combinations tie, not two, and one is in SD24. |
| Ref. 35 (Shepherd) misattributed as the event-attribution protocol | Cited alongside Philip *et al.* for the GAM+PR/FAR procedure (Results and Methods) | Removed from both; Philip *et al.*<sup>36</sup> alone is now cited for that procedure. Shepherd/storylines<sup>35</sup> is correctly kept where it was already used for the *daily counterfactual* framing, which is a genuine storylines application. | Shepherd 2018 is the storylines framework, not a probabilistic event-attribution protocol. |
| 1982–2000 GAM baseline inconsistent with 1950–1970/1950–1985 elsewhere | Unremarked | Flagged explicitly in Methods, with the direction of bias stated (conservative: a stricter pre-warming reference would raise, not lower, the contrast) | Did not fabricate an unverified "data availability" rationale — checked project docs first, found only that it's a pre-registered/locked parameter like the 150 °C-days threshold, and said exactly that. |
| Limitations: unmodelled confounders | Not discussed | New Discussion paragraph: Baltic Sea Oscillation (Lehmann *et al.* 2002), European aerosol brightening (Wild 2012), and GMST/AMO non-independence (Ting *et al.* 2009), tied explicitly to our own no-latent-level sign-flip finding | Reviewer's three specific citations, added as new references 49–51 — **flagging: I only had short-form pointers (author/venue/year) for refs 49–50 from the review document itself; volume and page numbers are marked "to be confirmed before submission" rather than invented.** |

Tests: none needed (Stage 4 changed only manuscript prose, no analysis code). 210/210 passing throughout.

**HANDOFF_review_changes.md is now fully worked through — Stages 0–4 complete.**

---

## Stage 3 — Figure and caption fixes (all 15 items)

Two items turned out to already be fixed (same pattern as several Stage 0/1 items) — checked against current captions before touching anything:
- **Fig. 2a** "90% CI" wording: current caption already said "whiskers spanning the seasonal min-max range" — the reviewer's copy must have had older wording. Left as caption-correct; fixed the underlying **figure** issue anyway (see below), which is the part that was still real.
- **Fig. 4b** "free y-scales undeclared": current caption already says "(note the independent PR axes)". No change needed.

Everything else was genuinely outstanding. Grouped by figure:

**Fig. 1** (caption-only, no plotting code changed): panel b line colour corrected "red" → "orange" (matches `SERIES_COLOURS["sd22_bottom"]` = `#D55E00`); the 2σ envelope sentence rewritten to the reviewer's exact suggested wording; panel c's caption rewritten so SNR = 2 is explicitly a descriptive reference line, not the emergence criterion, with the SD24 bottom SON (1.82, emerged) vs. SD22 bottom MAM (1.92, not emerged) example spelled out.

**Fig. 2** (`R/fig_02_fingerprinting.R`): panel a's points now filled/open keyed to `detected_any` (open = 0/4 seasons detected, e.g. sd22_bottom AMO/NAO — the min-max whisker for that combination clears zero and would otherwise misleadingly read as "detected"); panel a's series factor now uses the same explicit level order as panel b (previously implicit/alphabetical, causing the a/b ordering mismatch); panel c now plots all decades from the 1950s instead of starting at 1980 (the near-zero/negative pre-1980 bars are the method's noise floor, not something to hide).

**Fig. 3** (`R/fig_03_mhw_risk.R`) — the largest item:
- Panel b: risk-ratio annotated above each bar pair (data already existed in `mhw_pre_post_toe.csv`, just wasn't drawn).
- Panel c: implemented a genuine split violin (`GeomSplitViolin`, a self-contained ggplot2 extension — no new package dependency) with 25th/50th/75th-percentile lines, replacing plain side-by-side violins.
- Panel d: this required real new analysis, not just a plotting fix — `R/05_eva.R` gained `gev_return_level_ci()` (profile-likelihood, normal-approximation fallback, same pattern as the Stage 2 shape-parameter CI) and `gev_plotting_positions()` (Gringorten formula) so the return-level table now carries a CI per point and a new `eva_plotting_positions.csv` holds observed maxima at their correct empirical positions — the points had previously been drawn sitting exactly on the fitted curve at the curve's own tick return periods, which is not a fit diagnostic at all.

**Fig. 4** (`R/fig_04_event_attribution.R`): panel d's series factor was using the same level order as panels b/c, but a discrete ggplot y-axis puts the first level at the *bottom* while facet reading order puts it *first* (top-left) — reversed the levels for panel d only so the visual order now matches.

**Fig. 5** (`R/fig_05_record_shattering.R`): panel b's fill recoded from LRT significant/n.s. (uninformative — true for all 16 combinations) to the continuous ΔAIC (now −41 to −6 after the AIC sign-error correction below; originally shown as +10 to +45, which was wrong); panel d now joins against a complete (series × season) grid so all 16 cells render, with 0 shown explicitly for the 7 that previously left blank tiles.

| `outputs/tables/` additions | Why |
|---|---|
| `eva_plotting_positions.csv` | Fig. 3d observed-maxima scatter |
| (return_levels gained `ci_lower`/`ci_upper`/`ci_method` columns) | Fig. 3d ribbons |

Tests: +3 in `test-eva.R` (plotting positions sorted with increasing empirical return period; return-level CI brackets the point estimate; `run_eva_all` surfaces `plotting_positions`). No test changes needed for the pure-plotting fixes (figs 1, 2, 4, 5b/5d) since they don't change any analysis output, only how existing data is drawn — verified visually instead. 210/210 passing.

---

## AIC sign-error correction (post-Stage 4; external reviewer follow-up)

**Finding.** Extended Data Table 4's AIC values were computed with the wrong sign on the likelihood term. `extRemes::fevd()` stores the *negative* log-likelihood in `results$value`; `fit_gev_nonstationary()` (`R/05_eva.R`) used `AIC = -2*value + 2k` instead of `+2*value + 2k`. The bug dates from the original EVA commit (`27c5a64`), predating this review branch; Stage 2 task 2.4 investigated the resulting "AIC/LRT disagreement" without testing the identity ΔAIC = 2 − D, and wrongly attributed it to small-sample LRT behaviour.

**Evidence.** For nested models differing by one parameter ΔAIC = 2 − D ≤ 2 always. Recomputing D = 2(nllh_stat − nllh_ns) from the same fits reproduces every reported `p_lrt` exactly (e.g. sd22_surface JJA: D = 8.107, P = 0.0044), confirming the likelihoods and LRT were right and only the AIC formula was wrong. Different-n, jitter and Gumbel-vs-GEV explanations were ruled out (both fits use the same data vector and are GEV).

| Item | Before (wrong) | After (corrected) |
|---|---|---|
| AIC preference | stationary favoured 16/16 | non-stationary favoured 16/16 |
| ΔAIC (ns − stat) | +10.11 to +45.12 | −41.12 to −6.11 |
| AIC/LRT conflicts | 16/16 | 0/16 (can only occur for 0 < D < 2) |
| ED Table 4 AIC columns | e.g. −224.9 / −185.8 | e.g. 236.9 / 201.8 |
| Record-shattering counts, return levels, ξ | unchanged (AIC not used there) | unchanged |

**Code.** `fit_gev_nonstationary()` now computes AIC from `+2*nllh`, returns `nllh_*`, `df_*`, `lrt_stat`, warns if D < 0, and asserts AIC_ns = AIC_stat + 2·Δdf − D and that `lr.test`'s P matches the χ² tail of D; ED Table 4 CSV gains those columns; `_targets.R` keys `n_worse_aic` → `n_better_aic` (+ `n_lrt_aic_conflict`); Fig. 5b fill/subtitle updated. Tests: +3 in `test-eva.R`.

**Text.** Results (non-stationary GEV sentence): disagreement and "small-sample" explanation removed, replaced by agreement statement. Fig. 5b caption and ED Table 4 caption rewritten. Methods: AIC/LRT consistency identity stated; the "rule out disagreement" framing of the restart check removed.

**ED Table 4 redesign and independent validation.** The rendered table now shows `nllh_stationary`, `nllh_ns`, `lrt_stat` (D), `p_lrt_text` ("<0.001" instead of 0.000), both AICs and `delta_aic`; the two `convergence_*` columns (0 in all 32 fits) moved to the caption ("0 of 32 did not converge"). All 16 rows were re-fitted independently with `evd::fgev` (stationary and `nsloc` trend) and a hand-written GEV likelihood optimised with Nelder–Mead: negative log-likelihoods agree with the pipeline to < 1e-4 in every row; D ≥ 0 and ΔAIC ≤ 2 hold in all rows; ΔAIC = 2 − D to 1e-15; reported *P* equals the χ²₁ tail of D to 1e-15; AIC = 2·nllh + 2k to 1e-14. Slopes μ₁ are positive in all rows (0.015–0.043 °C yr⁻¹, i.e. 0.15–0.43 °C per decade) and correlate 0.98 with simple OLS slopes of the same maxima. Note: DJF fits use 74 annual maxima (the first winter, 1950, is incomplete), the other seasons 75.

A cumulative review copy of the manuscript (kept in step with `manuscript/draft.md` as the review rounds are worked through) is saved as `manuscript/draft_review-copy.md` for later side-by-side checking against `manuscript/draft.md` history.

**Discussion sentence added (record-shattering paragraph).** After the sentence aligning the baseline-stationary framing with the rest of the cascade: "Both the likelihood-ratio test (16 of 16 …) and AIC (16 of 16) support a time-varying location parameter (Extended Data Table 4), which is why we reference the classification to the 1950–1985 baseline rather than to a full-record stationary fit, whose tail would already include the warming it is meant to be compared against." Counts are injected from `numbers.json`. The frozen copy `manuscript/draft_review-copy.md` was refreshed to include it.

---

## ToE bootstrap-interval reporting (post-Stage 4; external reviewer follow-up)

**Finding.** `block_bootstrap_toe()` / `run_toe_one()` (`R/01_toe.R`) drop bootstrap replicates in which the signal never emerges by 2024 and take the 5th/95th percentiles of the survivors. Those replicates are right-censored (emergence after 2024), so the upper limit is biased early wherever >5% of replicates are dropped (5 of 16 combinations), and combinations with no point ToE (sd22_bottom MAM) can still receive an interval while others (sd22_surface JJA, 1.2% emerged) receive none. Intervals are 3–29 years wide (median 12 over the 14 emerged combinations). Note on the reviewer's wording: the bootstrap does re-estimate the LOWESS smoother and baseline μ/σ in every replicate; what is held fixed is the underlying signal (residual bootstrap), so signal-shape uncertainty is not propagated. Fig. 1 also drew no intervals although the caption claimed them for panels a and c.

**Decision.** Analysis code unchanged; the limitation is reported explicitly instead.

| Item | Before | After |
|---|---|---|
| Abstract | "ToE between 2005 and 2019" | "central ToE estimates between 2005 and 2019 (90% intervals 3–29 years wide)" |
| Results | "central ToE estimates spanning 2005 to 2019"; "the earliest emergence, 2005, is a three-way tie" | adds interval widths (median 12) and that central estimates are not precisely resolved dates; "three-way tie" replaced by "shared by three combinations… intervals overlap almost entirely, so the order is not resolved"; latest estimate (SD24 bottom SON 2019) noted as emerging in only 61% of replicates, so its upper limit is a lower bound |
| Methods | bootstrap described without censoring | states exclusion of non-emerging replicates, the early bias in the upper limit where >5% are excluded, and that signal-shape uncertainty is not propagated |
| Table 1 | toe_year, ci_lower, ci_upper, snr, permanent (NA shown as —) | `toe_table1_display.csv`: ToE ("n.e." where not emerged), 90% interval text, **% replicates emerged**, SNR, permanent (yes/no); † where <95% emerged; n.e. rows show lower bound only (sd22_bottom MAM) or "not estimable" (sd22_surface JJA); caption explains the exclusion |
| Fig. 1a | year only | year + bracketed 90% interval, † flag; dark text on light tiles |
| Fig. 1b | line only | shaded 90% interval band + "ToE = 2005 (90% CI 2001–2018)" label |
| Fig. 1c | caption claimed an interval | none shown (SNR was never bootstrapped); caption now says so |
| Fig. 1 caption | "Confidence intervals in a and c…" | describes intervals in a and b, the exclusion rule, † and a pointer to Table 1 |

**Code.** `format_toe_table1()` / `write_toe_table1_display()` (`R/01_toe.R`), new target `toe_table1_csv` (also a dependency of `manuscript_draft`), new numbers keys `toe.primary.ci_width_{min,max,median}` and `toe.primary.sd24_bottom.son.pct_emerged` (`_targets.R`), `R/fig_01_toe.R`. Tests: +1 (`test-toe.R`); 225/225 pass. This round is included in the cumulative review copy `manuscript/draft_review-copy.md` (AIC fix + Discussion sentence + ToE interval reporting).

---

## Non-independence of the 16 series–season combinations (post-Stage 4; external reviewer follow-up)

**Finding.** SD22/SD24 are adjacent sub-basins, each with surface and bottom series, driven by the same regional atmosphere, so the 16 series–season combinations are strongly dependent and the effective number of independent units is far below 16. An informal, **non-pipeline** check (not reported in the manuscript) found detrended seasonal-mean correlations of r ≈ 0.96 between SD22 and SD24 surface, r ≈ 0.4 between SD22 surface and bottom, SD24 surface–bottom r ≈ 0.9 in DJF/MAM falling to ≈ 0.2 in JJA, and an effective number of independent units of roughly 3–5 of 16 (participation ratio of the correlation matrix; method-dependent). The 10 record-shattering events are about five distinct episodes (six of ten in SD22 bottom, five of those in 2021–2024).

**Decision.** No code or new analysis; the limitation is stated qualitatively so that every number in the manuscript still comes from the pipeline.

| Item | Change |
|---|---|
| Abstract | "(strongly correlated records, not independent confirmations)" after the GMST "all 16" claim; record-shattering extremes "clustered in a few distinct episodes" |
| Results, ToE paragraph | new sentence: counts reflect consistency of one regional signal, not 16 independent confirmations |
| Results, record-shattering | new sentence: most events fall in SD22 bottom in successive recent seasons (Fig. 5d), so fewer distinct episodes than events |
| Limitations | new paragraph on dependence of the combinations, clustered events, no multiplicity correction, and that between-series differences are the informative use of the combinations; effective N explicitly not estimated formally |
| Not done | the optional "(on correlated records; see Limitations)" parenthetical on the non-stationary GEV sentence; Extended Data correlation/effective-N tables (would need new code) |

**Review copy.** `manuscript/draft_review-copy.md` is regenerated from `manuscript/draft.md` with every text change since the Stage 0–4 draft (commit `fdd13be`) marked: added text in red, removed prose in red strikethrough, changed table rows shown in red (old rows not shown). It uses inline HTML styles, which GitHub's markdown view strips; view it in an editor preview or convert it to .docx.

---

## Annual vs seasonal DLM: AMO sign and identifiability checks (post-Stage 4; external reviewer follow-up)

**Finding.** Extended Data Table 13's `gamma_headline` (AMO −0.560 to −0.984) is the **annual-series** DLM γ (identical to `fingerprinting_dlm.csv`), whereas Extended Data Table 1 and the counterfactual use the **seasonal** DLM (AMO series medians 0.309–0.763; positive in 14 of 16 individual seasonal fits, the two negatives non-significant; 2 of 16 detected, both positive). The Stage 2 / Task 2.9 identifiability sensitivities (no-level refit, fixed-Q/H grid; `run_dlm_qr_sensitivity_all`, `_targets.R` ~l.608) were run on the annual series for convenience and the Results then described "the AMO fingerprint's negative sign" as if it applied to the headline fits. The Q/H range quoted in Results (0.000–1.06) is the seasonal range but cited Extended Data Table 13 (annual, max 0.415). The annual fits also detect GMST in only 1 of 4 series (seasonal: 16/16), so they are not a stand-in for the headline model. The sign of the seasonal γ_AMO was never tested for robustness.

**Decision.** No code change; text and captions now state which model each statistic comes from and that the seasonal check was not done.

| Item | Change |
|---|---|
| Results (DLM paragraph) | Q/H range labelled as seasonal; new shortened passage: checks run on the annual DLM, annual γ_AMO negative and flips without the latent level (4/4; 4/12 overall) while the seasonal headline γ_AMO is positive in every series median; sign untested on seasonal fits, so seasonal γ_AMO (2/16 detected) is weakly constrained. Fixed-Q/H grid sentence scoped to "the annual fits"/"annual γ" |
| Methods | sensitivities stated to be run on the annual-series fits, not the seasonal fits; Q/H "recorded" per fit rather than "reported" in Extended Data Table 13 |
| Extended Data Table 13 caption | `gamma_headline` is the annual-series fit, not the seasonal headline γ of Extended Data Table 1 (can differ in sign, notably AMO) |
| Limitations | the AMO-sign caveat is rewritten to say the check was on annual fits and not repeated on the seasonal fits whose γ_AMO enters the counterfactual |

**Open (needs code, deferred by decision).** Running the no-level and fixed-Q/H checks on the seasonal fits would close this properly.

---

## Fig. 5a baseline marker (post-Stage 4; reader-clarity fix)

Yellow "elevated" tiles in 1950–1985 were easy to misread as early records. In the baseline period only *normal*/*elevated* are possible (elevated = at or above the baseline 10-year return level; 41 of 572 baseline cells, 7.2%); record-breaking and record-shattering are assigned only after 1985 (all 10 record-shattering events are 1990 or later). `R/fig_05_record_shattering.R`: a dashed vertical line at the end of the baseline (`baselines.primary[2] + 0.5`, read from `config/parameters.yml`) is added to every facet of panel a. Fig. 5 caption: baseline years are "to the left of the dashed vertical line… elevated marks exceedance of the baseline 10-year return level, not a record."
