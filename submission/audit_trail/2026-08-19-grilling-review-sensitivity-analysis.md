# Grilling review — fingerprinting sensitivity analysis

**Date:** 2026-08-19
**Scope:** Self-review of the Methods ("Detection and attribution" + Extended Data sensitivities) via an adversarial interview, escalating from the manuscript text into the underlying data, code, and git history once each layer was made available. Not a phase of the original NCC pipeline plan — a post-hoc review of what phase 3 (`2026-04-25-phase-3-fingerprinting.md`) produced.

**How to read this document:** each finding has (1) the issue, (2) the evidence that grounds it, and (3) a `PROPOSED ADDITION` block giving exact wording to drop into the manuscript, with a rationale comment. Nothing in this document has been applied to `draft.md` — these are proposals for you to accept, edit, or reject.

---

## Finding 1 (most serious) — the seasonal, lag-optimized DLM became headline 17 minutes after the simpler annual DLM disagreed with pre-set expectations, and this history is undisclosed

**Evidence:**
- `docs/plans/2026-04-25-phase-3-fingerprinting.md` originally specced the **annual** DLM as headline, with pre-registered "sanity targets" from `paper_outline.md`: *"DLM NAO γ ≈ 1.49–1.81... DLM AMO γ ≈ 1.59–1.96... If DLM γ values differ wildly (factor-of-2 or more), investigate before locking."*
- Git log: commit `55bee3f` (2026-04-25 10:08:49) added the annual DLM. Commit `bdd6369` (2026-04-25 10:25:24) — **17 minutes later** — added the seasonal, lag-optimized DLM and promoted it to headline, with commit message: *"Per user choice, fingerprinting headline is now seasonal DLM... Note: γ ranges differ from outline values (which came from a separate parallel DLM analysis). Manuscript narrative §2.2 will need updating."*
- The seasonal design has strictly more researcher degrees of freedom than the annual one it replaced (free per-season split + free lag search 0–5y, retaining only the RMSE-minimizing lag).
- The manuscript (`draft.md:116`) presents the seasonal, lag-optimized DLM as though it were the only design considered — no mention of the annual specification, the mismatch, or the pivot.

**Why it matters:** this is transparently logged in git (genuinely good practice), but as currently written the manuscript doesn't disclose that a simpler method was tried first, disagreed with prior expectations, and was replaced by a more flexible one partly in response. That sequence needs either an independent *a priori* justification or explicit disclosure — silence invites exactly the "garden of forking paths" reading.

**`PROPOSED ADDITION` — Methods, "Detection and attribution", after the sentence ending `...retaining the lag that minimises the RMSE` (`draft.md:116`):**

> We additionally fitted an annual (non-seasonal, zero-lag) specification of the same DLM as an independent check (Extended Data Table X). We adopted the seasonally-resolved, lag-optimised specification as our headline analysis because Baltic Sea marine heatwaves are known to be forced through mechanistically distinct, season-specific atmospheric pathways — summer atmospheric blocking versus wintertime advective heat flux from the North Atlantic<sup>25</sup> — which a single annual, zero-lag fit cannot resolve.

*Rationale: grounds the seasonal design in a mechanism argument you already cite (Gröger et al. 2024) rather than leaving the choice looking like it followed the more convenient numbers. This is the sentence a reviewer needs to see BEFORE learning the two specifications disagree (Finding 2), not after.*

---

## Finding 2 — the annual-DLM sensitivity contradicts the headline for AMO (sign-reversed in all four series) and weakens GMST significance, and this is currently undiscussed

**Evidence:**
- Headline (seasonal) AMO γ, `Extended Data Table 1` (`draft.md:227-238`): +0.31 to +0.76, all four series positive.
- Annual-DLM AMO γ, `outputs/tables/fingerprinting_dlm.csv`: −0.56 to −0.98, all four series negative.
- GMST: 16/16 seasonal fits detected (90% CI excludes zero); only 1/4 annual fits detected.

**Why it matters:** a sensitivity analysis that flips sign on a headline driver is the single most important robustness result you have — more informative than either TLS or proxy-OF — and it isn't mentioned anywhere in the draft.

**`PROPOSED ADDITION` — Discussion, in the limitations paragraph (after `draft.md:67`):**

> The annual, zero-lag DLM specification retained as a sensitivity (Extended Data Table X) yields an oppositely-signed AMO coefficient in all four series relative to the seasonal, lag-optimised headline. We interpret this as evidence that the AMO–temperature relationship is lag-dependent rather than concurrent — consistent with the multi-year lag window required to minimise RMSE in the seasonal fits — rather than as a contradiction of the GMST-driven warming signal, which is detected in both specifications. We nonetheless flag the AMO attribution specifically as more sensitive to model specification than the GMST and NAO results, and recommend it be read with corresponding caution.

*Rationale: this is not optional polish — a disagreement this large on a headline driver needs an explicit, named limitation, not silence. The proposed wording states the most defensible explanation (lag/phase mismatch) without overclaiming that it's proven.*

**Action item (not text):** add an Extended Data table for the annual-DLM sensitivity (data already exists in `fingerprinting_dlm.csv`; no new analysis needed, just a table + reference in the two additions above).

---

## Finding 3 — the proxy optimal-fingerprinting (OF) sensitivity is circular as implemented, confirmed in code

**Evidence:** `R/02_fingerprinting.R:40-46`:
```r
spl <- stats::smooth.spline(yr, v)      # fit to the SAME series being tested
forced <- stats::predict(spl, yr)$y
obs_trend    <- coef(lm(v ~ yr))[2]
forced_trend <- coef(lm(forced ~ yr))[2]
beta_pt <- obs_trend / forced_trend     # ratio of a trend to ~itself
```
`outputs/tables/fingerprinting_of.csv`: β = 0.9999999999999998, 1.0000000000000078, 0.9999999999999987, 1.0000000000000007 — indistinguishable from exactly 1 across all four series, which is the signature of comparing a series' trend to its own smoothed trend rather than to an independent forced-response pattern.

**Why it matters:** as coded, this cannot corroborate anything about the DLM's attribution — it's a near-tautology, not a sensitivity.

**Two fix options (either restores genuine independence — pick one, implement in `R/02_fingerprinting.R`, rerun `tar_make()`):**

1. **External forced pattern:** replace the self-fit spline with a regression of each series against GMST (already a pipeline input), i.e. `forced <- fitted(lm(v ~ gmst_annual))`.
2. **Leave-one-out across series:** fit the spline to the *other three* series' averaged trend, then evaluate the target series against that.

**`PROPOSED ADDITION` — Methods, replacing the current OF description in `draft.md:116` (use only once the code fix above is applied and the pipeline rerun):**

> ...and a proxy optimal-fingerprinting analysis, in which each series' trend is compared against a forced-response pattern derived independently of that series [— from GMST / from the leave-one-out mean of the other three series, whichever fix you implement —], with circular-block-bootstrap confidence intervals, is reported as an Extended Data sensitivity.

*Rationale: the current sentence ("smoothing-spline forced signal") is accurate to what the code does, which is exactly the problem — it needs to change once the code changes, not just be reworded.*

---

## Finding 4 — TLS is dropped for a principled reason, but the reason isn't stated in the text

**Evidence:** `submission/audit_trail/design_spec.md:30`: *"TLS produces implausibly large AMO scaling factors (β = 6.5–12.4) that reviewers will flag; DLM gives physically interpretable values."* `outputs/tables/fingerprinting_tls.csv` confirms β = 6.5–20.9 for AMO. Likely cause: TLS's errors-in-variables assumption (comparable noise variance in both variables) doesn't hold for these strongly autocorrelated climate series.

**`PROPOSED ADDITION` — Methods, `draft.md:116`, replacing "Total Least Squares regression... and a proxy optimal-fingerprinting analysis... are reported as Extended Data sensitivities":**

> Total Least Squares regression, an errors-in-variables estimator, was evaluated but not reported: it assumes comparable measurement-error variance in both variables, which is not appropriate for these strongly autocorrelated series, and yielded implausibly large scaling factors (β = 6.5–20.9 for AMO). A proxy optimal-fingerprinting analysis... is reported as an Extended Data sensitivity [see Finding 3 for the corrected form].

*Rationale: states a principled, checkable reason instead of silently omitting a method that was actually run.*

---

## Finding 5 — Methods promises Extended Data content that doesn't exist in the current draft

**Evidence:** `draft.md:116` promises both TLS and proxy-OF "as Extended Data sensitivities"; the actual Extended Data section (`draft.md:221-295`, Tables 1–5) contains neither, nor the annual-DLM sensitivity.

**Action item (not text):** once Findings 2–4 are resolved, add one Extended Data table covering all three sensitivities (annual DLM, corrected proxy-OF) side by side with the seasonal headline, so a reader can see the full robustness picture in one place rather than piecing it together from three separate CSVs.

---

## Summary table

| # | Finding | Type | Status |
|---|---|---|---|
| 1 | Seasonal DLM adopted post-hoc after annual DLM missed pre-registered targets | Disclosure gap | Text proposed above |
| 2 | Annual-DLM sensitivity sign-flips AMO vs. headline | Undiscussed limitation | Text proposed above |
| 3 | Proxy-OF is circular (β≈1 by construction) | Code bug | Fix + rerun required, then reword Methods |
| 4 | TLS dropped without stating why | Missing rationale | Text proposed above |
| 5 | Promised Extended Data content missing | Completeness gap | New ED table needed |
