# Implementation brief — Baltic MHW attribution revisions

Context for Claude Code. This brief comes from an external review of the manuscript draft, the five figures, and Extended Data Tables 1–5. The reviewer had no repository access, so all findings are inferences from the rendered outputs — **verify each against the actual code before acting.**

Suggested branch: `review/round2-fixes`

Work is ordered deliberately. **Stage 0 must complete first**, because roughly a third of the remaining items may resolve themselves or change shape once it does.

---

## Stage 0 — Diagnose the numbers/figures divergence

**Symptom.** Three figures carry values that differ from the Results text and Extended Data tables by factors of ~2–4×. In every case the figure is internally self-consistent (panel-to-panel cross-checks hold), while the text agrees with the tables but not the figures.

| Quantity | Text / Extended Data | Figure (read off axes, approximate) |
|---|---|---|
| Event-scale PR, SD22 bottom @ E2=150 | 4.20 (FAR 0.762), Ext. Table 3 | Fig. 4d: FAR printed 0.93, PR ≈ 15 |
| Event-scale PR, other three series | 1.77 / 1.77 / 1.62 | Fig. 4d: ≈ 2.1 / 3.4 / 1.85 |
| Pre/post MHW event-rate ratio | 1.38–2.21, Ext. Table 2 | Fig. 3b bars imply ≈ 3.2–4.3 |
| Record-shattering count | 60 (three places in text) | Fig. 5d cells sum to 33 |
| Mean duration increase | 208.8% (text, Ext. Table 2) | New abstract says 174.2% |

**Hypothesis to test.** The Methods state all manuscript numbers are auto-injected from `outputs/numbers.json` via `R/inject_numbers.R`. The pattern is consistent with figures regenerated from an updated pipeline while injection was not re-run, or was run against a stale `outputs/`.

**Tasks**
1. Check `git log` for divergence between figure-generating scripts and the last `inject_numbers.R` run; compare mtimes on `outputs/numbers.json` vs. the figure PNGs.
2. Re-run the full pipeline end to end from a clean `outputs/` and regenerate everything.
3. Diff the fresh `numbers.json` against the values currently in `draft.md` and Extended Data Tables 1–5. Produce a table of every changed value.
4. **Do not hand-edit numbers in the manuscript.** If injection is not covering some values, extend `inject_numbers.R` to cover them rather than patching prose.
5. Add a CI check or `make` target that fails if figures are newer than the last injection.

**Checkpoint: report the diff before proceeding.** Items in Stages 2–3 are conditional on which values turn out to be authoritative.

---

## Stage 1 — Baseline restructuring (Fig. 1)

**Problem A — undocumented baseline swap.** Methods and caption specify baselines 1950–1985, **1950–1980**, 1961–1990. Fig. 1d x-axis shows 1950–1985, 1961–1990, **1986–2010**. The conservative 1950–1980 baseline is absent; an undocumented 1986–2010 window replaced it.

**Problem B — 1986–2010 is not valid as a ToE reference level.** It postdates the 1988 regime shift, contains much of the warming being detected, and contains several of the ToE dates it is used to detect (SD22 surface MAM 2005, SD22 bottom DJF 2006). The resulting ToE delays are arithmetic consequences of a shifted reference level, not evidence about robustness.

**Tasks**
1. Restore **1950–1980** to the baseline set; keep 1950–1985 (primary) and 1961–1990 (WMO).
2. **Separate the baseline's two roles in the ToE code.** Currently one window sets both the reference level and σ. Split them:
   - reference level μ — pre-warming windows only;
   - noise amplitude σ — computed on **detrended** residuals, may come from any window including 1986–2010.
   This makes a recent window usable without contaminating the estimand.
3. Add a **baseline-length** sensitivity holding the end year fixed: 1950–1985 (36 yr), 1956–1985 (30 yr), 1966–1985 (20 yr). Length effects on σ are currently untested and matter more for ToE than start-date effects.
4. Report σ per window in Extended Data. If σ differs materially across eras, that is a finding (variance change under warming) and it undermines the fixed-envelope assumption in Fig. 1b.
5. **Replace Fig. 1d's three discrete columns with ToE as a continuous function of baseline end-year** (1975–1995, 1-yr steps, one line per series–season). Far more informative than three points and shows directly whether ToE slides or is stable.
6. Fig. 1d currently drops non-emerged combinations silently, so point counts differ per column. Annotate n emerged per baseline.

**Relocate, don't delete, the recent-baseline comparison.** It is a legitimate question in two other places:
- **MHW detection climatology.** The 90th-percentile threshold currently derives from 1950–1970. Hobday et al. (*Prog. Oceanogr.* 2016) recommend ~30 yr. Add a 1991–2020 climatology variant and report both — this answers the ecologically relevant question (anomalous relative to what current communities are adapted to).
- **A standalone shifting-baseline diagnostic** in Extended Data, under its own name, quantifying how far the reference frame itself has moved.

---

## Stage 2 — Analysis changes

### 2.1 ToE permanence (Critical)
Fig. 1b shows the SD22 bottom JJA LOWESS signal re-entering the 2σ envelope ~2011–2015 after emerging in 2005. The manuscript says "permanently emerged" throughout.

- Inspect the ToE function: confirm whether it latches at the first 5-consecutive-year exceedance and permits later re-submergence.
- If so, add a `permanent` flag per series–season recording whether the signal stayed above threshold from ToE to 2024, and report the count.
- Replace "permanently emerged" with "first sustained emergence" wherever the flag is FALSE. Document the convention in Methods.

### 2.2 Bootstrap autocorrelation (Fig. 3a)
Methods specify "independent resampling of reference and current daily values." Daily sea temperature is strongly autocorrelated; CIs are ~±0.10 on PR 1.7–2.2, implausibly tight.

- Replace with a **block bootstrap**; select block length from each series' ACF decorrelation timescale.
- This also makes uncertainty treatment consistent with the 5-yr block bootstrap already used for ToE CIs.
- Expect CIs to widen substantially. Point estimates should be unaffected.

### 2.3 GEV shape parameter instability (Figs. 3d, 5c)
Fig. 3d shows 1,000-yr return levels reaching ~8.5 °C (SD24 surface MAM) — physically implausible for a Baltic seasonal-mean surface anomaly. Curves show ξ of opposite sign across seasons of the same basin (SD22 bottom MAM bounded, surface MAM near-linear), which usually indicates ξ is poorly constrained rather than genuinely season-dependent.

- Report ξ with CI for all 16 series–season fits in Extended Data.
- Test a shape parameter **pooled across seasons within a series**, and/or a weakly informative prior on ξ; compare return levels.
- Add **profile-likelihood CIs on the baseline 1,000-yr return level**, and recount record-shattering exceedances against the **upper** bound. If the count survives, the finding is much strengthened; if not, it is largely an extrapolation artefact. The new abstract already claims exceedance of an "upper bound" — this analysis is what would justify that wording.
- Flag return levels beyond the 100-yr period with an explicit extrapolation caveat (75 annual maxima).

### 2.4 AIC vs. LRT conflict (Ext. Table 4, Fig. 5b)
All 16 combinations: non-stationary GEV has **worse** AIC (by ~14–44 units) but LRT p < 0.001. Fig. 5b shows all bars red ("p<0.05"), visually asserting non-stationary preference. Text says "significantly improved fit."

- A 40-unit AIC gap alongside p < 0.001 is not marginal — inspect whether non-stationary fits are converging to degenerate scale/shape parameters. Check convergence codes and refit with multiple starting values.
- Report both criteria in Fig. 5b or its caption; address the disagreement in Methods.
- Correct text to "a statistically detectable location trend" unless the investigation supports something stronger.

### 2.5 GAM end-point flexibility (Fig. 4a)
The `s(year, k=8)` REML smooth tracks the final 3–4 observations almost exactly, driving recent residuals toward zero, compressing the counterfactual in the 2014–2024 factual period and inflating PR. The rise from 4.20 to ~15 is consistent with this mechanism.

- Report effective degrees of freedom of the smooth.
- Sensitivity: refit with lower `k`, and with a penalised-linear or monotone alternative; recompute PR under each.
- **This is the most important robustness check in the paper** — the GAM trend defines the counterfactual, which defines the headline result.

### 2.6 Counterfactual negative values (Figs. 2d, 4a)
Fig. 4a's green counterfactual shows flat segments pinned at zero (~1967–1970, ~1984–1990) — signature of clamping or of negatives rendered at the axis floor. Fig. 2d's grey counterfactual line and ±1 s.d. band descend below zero, reaching ≈ −20 days/yr.

- Determine whether clamping is applied. If yes, document in Methods and report how many years are affected per series. If no, the PR calculation is operating on physically impossible values.
- Fig. 2d: replace mean ± 1 s.d. with across-series range or min–max. With n=4 an s.d. envelope is a weak summary and it violates the zero bound.

### 2.7 Counterfactual γ handling (Ext. Table 1)
Counterfactual uses the **median** seasonal γ as a single per-series value. For sd24_bottom, GMST γ spans 0.878–2.446 across seasons (~3×). Additionally, sd22_bottom AMO has `n_detected_seasons = 0` yet γ_AMO = 0.309 is subtracted.

- Apply **season-specific γ** to the months of each season rather than a series-wide median.
- Add a variant excluding undetected drivers from the counterfactual; compare attributable MHW days. This may explain the non-monotonic 2000s→2010s dip in Fig. 2c.

### 2.8 Lag selection (Methods)
Lag chosen by RMSE minimisation across 3 (NAO) × 6 (AMO) candidates × 4 series × 4 seasons × 2 drivers = 48 fits. Data-adaptive selection with no correction inflates γ and detection rates.

- Add a fixed-lag sensitivity (physically motivated, e.g. NAO lag 1, AMO lag 3) and confirm conclusions hold.
- Report selected lags per combination in Extended Data.

### 2.9 DLM identification (Methods)
Random-walk latent level and GMST are near-collinear over 75 yr; the split between γ·GMST and α_t is governed by the Q/R ratio, which is not reported.

- Report estimated Q_α/R per series–season–driver in Extended Data.
- Sensitivity: refit without the latent level, and across a range of fixed Q/R; report how γ_GMST moves.
- `Q = 0` for the regression coefficient (time-invariant γ) is currently unjustified — either justify as a deliberate conservative choice in Methods or test `Q > 0`.

### 2.10 Duration statistics (Fig. 3c, Ext. Table 2)
Duration is strongly right-skewed and reported only as a mean (208.8% / 174.2% depending on source), which is dominated by a few long events and unstable between runs.

- Compute and report **median** duration change alongside the mean, per series.
- Add medians and IQRs to Fig. 3c (see Stage 3).

---

## Stage 3 — Figure and caption fixes

Each item is a caption promising something the figure does not show, or vice versa. Fix the **figure** where the element is informative; fix the **caption** only where the figure is correct as drawn.

| Fig. | Issue | Action |
|---|---|---|
| 1b | Caption says "red line"; plotted orange | Caption |
| 1b | "2σ baseline-residual envelope" ambiguous | Caption: "horizontal grey band = 1950–1985 baseline mean ± 2σ of LOWESS residuals, held fixed" |
| 1c | Caption calls SNR=2 "the conventional emergence threshold", but 3 bars fall below it while only 2 are n.e. (SD24 bottom SON 1.82 emerged; SD22 bottom MAM 1.92 not) | Caption must state SNR is a descriptive magnitude diagnostic, **not** the emergence criterion |
| 2a | Whiskers are seasonal min–max but caption invokes "90% CI excluding zero"; SD22 bottom AMO whisker (0.004–0.634) reads as detected, Table 1 says 0/4 | **Figure**: plot CIs, or keep min–max and add filled/open points keyed to `n_detected_seasons` |
| 2a/2b | Different series orderings in adjacent panels | Align |
| 2c | Caption says "annual count"; figure shows decadal means | Caption. (Numbers verify: decadal means integrate to 552/573/556/721 post-2010, matching the stated 552–723) |
| 2c | Starts at 1980s; 1950s–1970s omitted | **Figure**: plot all decades from 1950s. Early negatives are informative — they show the method's noise floor |
| 3b | Caption promises risk-ratio annotations above bar pairs; absent | **Figure**: restore. These are what let a reader check against Ext. Table 2 |
| 3c | Caption promises split violins, median lines, IQR boxes; none present | **Figure**: restore all three |
| 3d | Caption promises 95% profile-likelihood ribbons; absent | **Figure**: restore |
| 3d | Caption says points are "observed annual maxima" but they sit exactly on fitted curves at tick positions | **Figure**: plot observed maxima at Gringorten/Weibull plotting positions — the scatter is the main fit diagnostic |
| 4b | Free y-scales undeclared | Caption |
| 4d | Series ordering reversed vs. 4b/4c | Align |
| 5b | Legend has one category ("p<0.05"); uninformative | Recode fill to encode the AIC comparison (see 2.4) |
| 5d | 7 of 16 cells blank | Render explicit zeros |

---

## Stage 4 — Text changes (after Stages 0–3 settle)

- **Data provenance (Critical).** Neither abstract nor Methods names the model/reanalysis product behind the 75-yr depth-resolved series. Add product name, version, forcing period, and known biases at sub-divisional spatial-average scale.
- **"Permanently emerged"** → conditional on 2.1.
- **"Coherent multi-driver forcing from GMST, NAO and AMO"** → reflect the detection hierarchy (GMST 16/16, NAO 5/16, AMO 2/16); NAO and AMO are both 0/4 in sd22_bottom.
- **"NAO detected in multiple seasons across all four series"** (Results) → factually wrong per Ext. Table 1; correct.
- **"Robust to the choice of intensity threshold"** → Fig. 4b shows SD22 bottom PR varying 2.5→15 with a step change at 130–140. Restate as: direction and detectability are threshold-insensitive, magnitude is not. Also explain how the 150 °C-days headline threshold was chosen, given it sits just above the step.
- **"ToE timing is robust to baseline choice"** → replace with quantified spread once Stage 1 completes.
- **"33 recent seasonal extremes"** → Fig. 5d is a whole-record count (1950–2024); state how many fall post-2010.
- **"century-scale return level"** (new abstract) → Fig. 5c uses the **1,000-year** level. Reconcile.
- **"upper bound of the pre-warming... return level"** (new abstract) → no such bound is currently computed; conditional on 2.3.
- **Counterfactual divergence "from the late 1990s onward"** → Fig. 2d shows separation from ~1988–1990, coinciding with the regime shift. Correcting this strengthens the argument.
- **"earliest emergence occurs in SD22"** → SD24 surface MAM also 2005; three combinations tie.
- **Limitations**: add Baltic Sea Oscillation (Lehmann et al., *Boreal Environ. Res.* 2002) and European aerosol brightening (Wild, *Science* 2012) as unmodelled confounders. AMO/GMST double-counting (Ting et al., *J. Climate* 2009) should be acknowledged.
- **Ref. 35 (Shepherd et al. 2018)** is the storylines framework, not a probabilistic event-attribution protocol; Philip et al.<sup>36</sup> is the correct methodological citation for the GAM+PR/FAR procedure.
- **1982–2000 GAM baseline** is inconsistent with all other layers (1950–1970, 1950–1985). If forced by data availability, state so — and note it makes PR a conservative lower bound.

---

## Working notes

- Commit in stages, one logical change per commit, so individual analysis changes can be reverted independently of figure/caption fixes.
- After each analysis change in Stage 2, re-run injection and confirm figures and text move together.
- Several Stage 2 changes (2.2, 2.3, 2.5) will likely **widen uncertainty or reduce effect sizes**. That is expected and is the point; do not tune toward preserving current values.
- Reviewer's figure readings are pixel estimates. Where a discrepancy is small, verify against `numbers.json` before treating it as real. Where it is 2–4× (Stage 0 table), reading error is not a plausible explanation.
