# NCC Pipeline — Design Spec

**Project:** Western Baltic Marine Heatwaves (1950–2024) — submission to *Nature Climate Change*
**Lead author:** Gui · **Senior author:** Christian Möllmann
**Date:** 2026-04-24
**Status:** Draft for review

---

## 1. Goal

Take the existing five-layer detection-and-attribution analysis (described in `paper_outline/paper_outline.md`) from "scientifically settled, scattered across 7 folders" to a *Nature Climate Change* submission. The work is consolidation, methodological lock-in, reproducibility infrastructure, and writing — not new science.

Success = NCC submission package: locked numbers, regenerable figures, public GitHub + Zenodo repo, complete manuscript markdown, cover letter, suggested reviewers.

## 2. Scope decisions

- **Target journal:** *Nature Climate Change*. Format and length constraints follow NCC author guidelines.
- **Timeline:** No fixed deadline. Quality over speed. Gate-based, not week-based.
- **Approach:** Hybrid — repo-first infrastructure (~2 weeks of setup), then sequential lock-then-write per layer.
- **Existing folders:** The 7 existing analysis folders under `final_analyses/` stay untouched as historical record. The new pipeline reads from harmonised copies in its own `data/raw/`.
- **Manuscript format:** Single markdown file (`manuscript/draft.md`) for Christian's eyes only. Christian shares with Gui later. Drop Quarto / GitHub PR collaboration mechanics for now.
- **External review gate:** One trusted colleague reads the locked draft before the submission package is built.
- **Execution responsibility:** Christian (with Claude-Code assistance) builds the canonical pipeline, executes the reruns, and produces the working draft through Phase 5. Gui takes over from Phase 6: lead-author revisions, external-review coordination, and submission packaging.

## 3. Methodological decisions locked during brainstorm

These differ from the current `paper_outline.md` and will change some headline numbers when reruns execute:

1. **Fingerprinting headline = DLM.** TLS demoted to Extended Data sensitivity. Rationale: TLS produces implausibly large AMO scaling factors (β = 6.5–12.4) that reviewers will flag; DLM gives physically interpretable values (γ ≈ 1.5–2.0) and explicitly separates confounded slow trends via the latent random-walk level.
2. **Counterfactual reconstruction removes GMST + AMO** (both via DLM coefficients). GMST-only counterfactual retained as Extended Data sensitivity. Pre-empts the reviewer question "what about AMO contribution?" and likely *increases* the attributable MHW-day burden.
3. **Record-shattering classification uses non-stationary GEV** as primary. Stationary GEV retained as Extended Data sensitivity. Rationale: the rest of the cascade rejects stationarity, so a stationary classification is internally inconsistent. Non-stationary baselines will *reduce* record-shattering counts because the reference rises with the trend; this is methodologically honest.

## 4. Repository layout

New folder, sibling to existing analysis folders:

```
/Users/christianmollmann/Documents/Papers/Gui/final_analyses/
└── ncc_pipeline/
    ├── README.md
    ├── _targets.R
    ├── renv.lock
    ├── config/
    │   ├── parameters.yml
    │   └── series.yml
    ├── data/
    │   ├── raw/
    │   │   ├── temperature/   (4 series: SD22 surface, SD22 bottom, SD24 surface, SD24 bottom)
    │   │   └── drivers/       (GMST, NAO, AMO; harmonised long-format)
    │   └── processed/         (gitignored; targets-built intermediates)
    ├── R/
    │   ├── 00_data_prep.R
    │   ├── 01_toe.R
    │   ├── 02_fingerprinting.R
    │   ├── 03_probabilistic.R
    │   ├── 04_event_attribution.R
    │   ├── 05_record_shattering.R
    │   ├── 06_changepoint.R
    │   └── fig_*.R
    ├── outputs/
    │   ├── tables/
    │   ├── figures/main/        (Fig 1–5: PDF + 600 dpi PNG, NCC dimensions)
    │   ├── figures/extended/
    │   ├── numbers.json         (machine-readable manifest of every headline number)
    │   └── sessionInfo.txt
    ├── manuscript/
    │   ├── draft.md             (single working file, Christian-only)
    │   ├── refs.bib
    │   ├── inject_numbers.R     (pulls values from numbers.json into draft.md placeholders)
    │   └── cover_letter.md
    ├── docs/
    │   └── 2026-04-24-ncc-pipeline-design.md   (this file)
    └── submission/              (final assembled package; built last)
```

## 5. Pipeline orchestration

### 5.1 `_targets.R`

The R `targets` package wires every step into a DAG. One command (`tar_make()`) reproduces every number, table, and figure in the paper. Outputs are cached and re-execute only when inputs change. `tar_visnetwork()` produces a workflow diagram included as Extended Data.

### 5.2 `config/parameters.yml` — single source of truth

Once a layer is signed off, its parameters are frozen here. Downstream reruns inherit them. No methodological constants live in scripts.

```yaml
baselines:
  primary: [1950, 1985]
  conservative: [1950, 1980]
  wmo: [1961, 1990]

toe:
  lowess_f: 0.15
  threshold_sigma: 2.0
  min_persistence_years: 5
  bootstrap_n: 1000
  bootstrap_block_years: 5

fingerprinting:
  of:
    spline_method: "gcv"
    bootstrap_n: 1000
  tls:                          # sensitivity only; not headline
    nao_lag_search: [0, 2]
    amo_lag_search: [0, 5]
  dlm:                          # headline method
    package: "KFAS"
    seed: 20260424

mhw:
  definition: "hobday2016"
  threshold_pct: 90
  min_duration_days: 5
  climatology_window_days: 11
  reference_period: [1950, 1980]

probabilistic:
  ref_period: [1950, 1970]
  current_period: [2010, 2024]
  bootstrap_n: 10000

event_attribution:
  gam_k: 8
  gam_method: "REML"
  e2_threshold_main: 150
  e2_threshold_grid: [60, 200, 10]
  bootstrap_n: 5000
  factual_period: [2014, 2024]
  early_period: [1982, 2000]

eva:
  return_periods: [10, 50, 100, 500, 1000, 2000]
  pot_threshold_pct_search: [95, 93, 90]
  pot_min_exceedances: 25
  pot_decluster_run_length: 3
  bootstrap_n: 1000
  classification: "non_stationary"   # primary; "stationary" is sensitivity

counterfactual:
  primary_drivers: ["GMST", "AMO"]   # both removed via DLM coefficients
  sensitivity_drivers: ["GMST"]      # GMST-only as comparison

random_seed_global: 20260424
```

### 5.3 `numbers.json`

Every number that appears in the manuscript is generated by code and written to `outputs/numbers.json`, then injected into `manuscript/draft.md` via `inject_numbers.R`. No retyping. Eliminates "draft says 2005, table says 2007" errors.

Example entries:
```json
{
  "toe.sd22_bot_jja.year": 2005,
  "toe.sd22_bot_jja.ci_lower": 2000,
  "toe.sd22_bot_jja.ci_upper": 2010,
  "fingerprinting.dlm.gmst.sd22_bot.gamma": 1.38,
  "probabilistic.pr.range_min": 7.7,
  "probabilistic.pr.range_max": 9.8
}
```

### 5.4 Reproducibility envelope

- `renv` for R package version pinning, `renv.lock` committed.
- R version pinned in `README.md`.
- `sessionInfo()` snapshotted to `outputs/sessionInfo.txt` on every full run.
- Global random seed (`20260424`) for all bootstraps.
- At submission: push `ncc_pipeline/` to public GitHub repo, mint Zenodo DOI. Satisfies NCC code-availability requirement.

## 6. Layer lock sequence

Order respects dependencies (later layers consume earlier outputs).

| Order | Layer | Depends on | Sign-off criteria |
|---|---|---|---|
| 1 | Data prep (`00`) | — | All 4 series + 3 drivers harmonised; QC report shows no gaps/outliers; single canonical CSV per series replaces the duplicate copies floating across the existing folders |
| 2 | Changepoint (`06`) | Data | PELT + Bai-Perron results justify the 1950–1985 primary baseline; this is currently asserted in the outline and needs a defensible figure for NCC reviewers |
| 3 | ToE (`01`) | Data, Changepoint | ToE years + 90% CIs locked; SNR table locked; baseline-sensitivity panel produced |
| 4 | Fingerprinting (`02`) | Data, ToE | DLM scaling factors (γ) locked as headline; OF detection confirmed; TLS run for sensitivity only |
| 5 | Probabilistic (`03`) | Data, ToE | PR, FAR, KS test results locked; pre/post-ToE distribution shifts locked |
| 6 | Event Attribution (`04`) | Data, Fingerprinting (DLM coefficients) | E2 = 150 °C-days FAR locked; threshold-sensitivity grid produced |
| 7 | Record-Shattering EVA (`05`) | Data, ToE, Changepoint | Non-stationary GEV classification locked as primary; stationary as Extended Data |

**Per-layer lock workflow:**
1. Migrate existing R script from old folder into `R/0X_*.R`, refactored to read `config/parameters.yml` and write to `outputs/`.
2. Run; compare numbers against `paper_outline.md` values (sanity check).
3. Resolve discrepancies (where the methodological decisions in §3 will surface as number changes).
4. Christian signs off. Parameters frozen. Layer marked locked in `numbers.json`.
5. Move to next layer.

## 7. Writing & handoff workflow

```
Christian + analysis pipeline ──► draft.md ──► Christian reviews ──► hands to Gui
                                                                          │
                                                              Gui revises and finalises
```

**Section drafting order** (after analyses lock):
1. Methods (descriptive; follows locked code 1:1)
2. Results (each subsection drafted as its layer locks; numbers auto-injected from `numbers.json`)
3. Figures (one R script per main figure; outputs go to `outputs/figures/main/`)
4. Discussion
5. Introduction
6. Abstract
7. Cover letter + suggested reviewers

**Handoff:**
- `manuscript/draft.md` is for Christian only during build.
- Christian hands the locked draft to Gui at the end of Phase 5.
- Gui takes lead-author revisions from there.

## 8. Phases & gates

No deadlines. Each phase exits when its gate is met.

| Phase | Gate to exit |
|---|---|
| **0. Repo bootstrap** | `ncc_pipeline/` exists, `_targets.R` runs end-to-end on stub functions, `renv` initialised, `README.md` + `parameters.yml` committed |
| **1. Data lock** | One canonical CSV per series; QC report; old duplicate CSVs explicitly enumerated and superseded |
| **2. Layer locks (×7, dependency order)** | Each layer: numbers regenerated, sanity-checked, discrepancies resolved, Christian signs off, parameters frozen |
| **3. Figure lock** | All Fig 1–5 + Extended Data figures rendered at NCC spec from locked outputs; `numbers.json` complete |
| **4. Methods + Results draft** | `draft.md` Methods and Results sections written, every number auto-injected, Christian signs off |
| **5. Discussion + Intro + Abstract** | Full `draft.md` complete and internally coherent, Christian signs off |
| **6. External review** | One trusted colleague reads locked draft, comments addressed |
| **7. Submission package** | Cover letter, suggested reviewers, data + code availability statements, Zenodo DOI minted, GitHub repo public, all checklist items ticked |

Two natural pause points where the plan may need rethinking:
- End of Phase 2 — numbers may differ enough from the outline that the narrative shifts.
- End of Phase 5 — full draft may suggest reframing before external review.

## 9. Pre-submission checklist (built up as work proceeds)

- [ ] All numbers in `draft.md` pulled from `numbers.json` — no hardcoded values
- [ ] Every figure regenerable from `tar_make()` from raw data
- [ ] `renv.lock` + `sessionInfo()` snapshot committed
- [ ] Data availability statement (provenance of the 4 temperature series)
- [ ] Code availability statement (GitHub URL + Zenodo DOI)
- [ ] CRediT author contributions table
- [ ] Cover letter (NCC-specific framing: "first integrated five-layer D&A framework for a semi-enclosed sea")
- [ ] 4–6 suggested reviewers, no conflicts of interest
- [ ] Extended Data complete: TLS fingerprinting sensitivity, GMST-only counterfactual, stationary EVA classification, full per-baseline ToE tables, `targets` workflow diagram

## 10. Out of scope (explicit)

To avoid scope creep:
- No new analytical methods beyond the five layers in `paper_outline.md`.
- No coupled-model SSP-scenario attribution (observational framework only, as Methods §3.5 already states).
- No biological response variables (recruitment, growth, distribution) — Discussion mentions but doesn't analyse.
- No additional ICES subdivisions beyond SD22 and SD24.
- No spatial/grid-resolved analysis — series-level only.
- No revision of the five-layer cascade structure itself.

## 11. Open questions deferred to implementation

These were not resolved during brainstorm and will be answered when their layer is reached:
- Exact provenance string for the 4 temperature series (needed for Data Availability statement).
- Identity of the trusted external reviewer (Phase 6 gate).
- Suggested-reviewer list (Phase 7 gate).
- Whether to mint the Zenodo DOI before or at submission.
