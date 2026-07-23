# NCC Pipeline — Plan 9: Post-Review Revisions (Baseline, EVA, Figures, Manuscript)

**Goal:** Record the round of revisions made on 2026-07-23 during a senior-author
read-through of the figures and manuscript. These changes swap a climatological
baseline, make the record-shattering EVA statistically defensible, fix two
figure-vs-analysis artifacts, expand the Methods, and reconcile the manuscript
prose. This plan preserves the *rationale* per the convention in `CLAUDE.md`
(non-trivial changes get a phase plan; the original design spec
`docs/2026-04-24-ncc-pipeline-design.md` is left as a historical snapshot).

**Working directory:** `/Users/christianmollmann/Documents/GitHub/MHW_WBS/ncc_pipeline/`

**Status:** Implemented and committed. Full suite passes (135 tests); pipeline
rebuilds with no errored targets and no missing injection keys.

---

## 1. Climatological baseline swap (config)

- [x] `baselines.conservative [1950, 1980]` → `baselines.recent [1986, 2010]`
      (renamed key; the `toe_conservative*` targets, CSV, figure label and
      report prose renamed to `recent`).
- [x] `mhw.reference_period [1950, 1980]` → `[1986, 2010]` (the Hobday
      day-of-year climatology).

**Rationale:** `[1950, 1980]` appeared in two independent config roles. Both were
moved to a recent 1986–2010 reference at the senior author's request.

**Effects (expected and observed):**
- The 1986–2010 ToE sensitivity baseline sits inside the warmed period, so its
  2σ envelope is higher → emergence collapses in that arm (primary 14/16 vs
  recent 5/16). The headline ToE uses `baselines.primary` (1950–1985) and is
  unaffected. The "robust to baseline choice" sentence was rewritten accordingly.
- The warmer MHW climatology raises the 90th-percentile threshold, so pre-ToE
  events become rarer → MHW risk ratios rose (≈1.4–2.2 → 3.2–4.3) and
  event-attribution PR/FAR changed. These flow into the manuscript via `{{num}}`.

## 2. Record-shattering EVA made defensible (`R/05_eva.R`, config)

**Problem found in review:** (a) ~45 spurious "record-breaking" events in the
1950s (running maximum seeded at the series start makes year 1 always a record;
matches the 1/t null); (b) 27 MAM "record-shattering" events (13+13 in the two
surface series) whose "1000-year" return level was exceeded every ~6 years —
because a free GEV shape parameter on ~36 baseline maxima drifts strongly
negative (MAM surface ξ = −0.45 / −0.31), imposing a spuriously low bounded tail.

**Changes (all config-driven under `eva.*`):**
- [x] `rs_tail: "Gumbel"` — fix the shape at zero; a free GEV shape is unreliable
      on ~36 maxima.
- [x] `rs_return_period: 100` — a level the record length can support (1000 cannot).
- [x] `rs_classify_bound: "upper_ci"` — classify against the upper 95% CI of the
      return level, not the over-confident point estimate.
- [x] Record-breaking redefined: exceeds the **1950–1985 baseline maximum**
      (fixed reference), evaluated on **post-baseline years only**. Baseline
      years define the reference and are normal/elevated by construction.
- [x] Completeness filter in `seasonal_anomaly_max`: keep only seasons with all
      three constituent months, dropping the boundary winters from the DJF
      Dec→year+1 convention (the December-only final winter — itself flagged
      record-shattering — and the first winter lacking its December).
- [x] Non-stationary classification promoted to **co-headline** (reported in the
      main text, not as an Extended Data sensitivity). Note this **reverses** the
      original design spec (line 32/138: non-stationary as primary, stationary as
      sensitivity), which had already been superseded in an earlier phase.
- [x] Output column `rl_1000_ns` → `rl_rs`; new filtered table
      `record_shattering_sensitivity_events.csv` (the non-stationary shattering
      events, for Extended Data Table 5).

**Effect:** record-shattering total 60 → 33 (MAM 27 → 10), non-stationary 4; the
1950s record-breaking artifact removed; panel c's phantom 2025 winter gone.

## 3. Event attribution figure fixes (`R/04_event_attribution.R`, `R/fig_04_*`)

- [x] Floor the de-forced counterfactual E₂ at zero (a cumulative intensity
      cannot be negative). Result-neutral: all thresholds are > 0, so PR/FAR are
      unchanged; only the sub-zero excursions in panel a are removed.
- [x] Refacet panels b/c into per-series small multiples; add PR 95%-CI whiskers
      + a no-effect line to panel d and unclip the FAR labels.

**Not changed (senior author's decision):** the 1982–2000 early period, the
2014–2024 factual window, and the E₂ = 150 °C-days headline threshold. The
SD22-bottom PR = 15 remains a zero-counterfactual / continuity-correction result
and is flagged as such in the Fig. 4d caption; the abstract no longer leads on it.

## 4. Methods expansion + new references

- [x] Expanded every Methods subsection from a skeleton line to a full paragraph
      with rationale, and added method citations (refs 42–48: Cleveland 1979;
      Hegerl et al. 1997; Allen & Stott 2003; Ribes et al. 2013; Schlegel & Smit
      2018; Wood 2011; Coles 2001), all verified against OpenAlex.

## 5. Figure season order + numbers robustness

- [x] `SEASON_LEVELS = c("DJF","MAM","JJA","SON")` in `figures_theme.R`, applied
      at every season aesthetic (was ggplot's alphabetical DJF, JJA, MAM, SON).
- [x] Added `mhw.risk_ratio.range_min/max` and `mhw.duration_change_pct.range_min/max`
      keys so Results ranges track the true across-series min/max (the risk-ratio
      lower bound had gone stale at 3.73; the real minimum is 3.24).

## 6. Abstract + manuscript prose

- [x] Abstract no longer leads with PR = 15; it closes on the record-shattering
      result (33 extremes beyond the pre-warming century-scale return level),
      which earns the "beyond historical precedent" title and is defensible.
- [x] Extended Data Table 5 retitled/repointed to list the 4 non-stationary
      events; Fig. 5 title now names both classifications; Fig. 2c/2d Results text
      reconciled with the redesigned decadal-bar panel; minor prose polish.

---

## Verification

```bash
R -e "targets::tar_make()"                    # no errored targets, no missing keys
R -e "testthat::test_dir('tests/testthat')"   # 135 pass
```

Key result deltas vs. the pre-revision state: record-shattering 60 → 33
(non-stationary 4); 1950s record-breaking 45 → 0; MHW risk ratios ≈1.4–2.2 →
3.2–4.3; ToE recent-baseline arm 14/16 → 5/16 (headline ToE unchanged).
