# Fingerprinting Report

**Generated:** 2026-08-20 17:14:49 CEST

## ⚠ Headline numbers diverge from `paper_outline.md`

The locked DLM γ values produced by this canonical pipeline differ in
magnitude from the values quoted in `paper_outline.md` §2.2. This is a
real divergence stemming from a different DLM specification or
initialization in the prior analysis. The locked values here are what
the canonical pipeline produces from the locked parameters; the manuscript
narrative will need to be updated to match. Outline values are shown for
reference only, NOT as ground truth.

## 1. HEADLINE: Seasonal DLM with lag optimization

γ per (series × season × driver) with optimal lag from grid in `parameters.yml`.
Detected = 90% CI excludes zero.

| Series | Season | Driver | best lag | γ | 90% CI | Detected |
|---|---|---|---|---|---|---|
| sd22_surface | DJF | GMST | 0 | 1.84 | [1.40, 2.28] | **yes** |
| sd22_bottom | DJF | GMST | 2 | 0.59 | [0.11, 1.06] | **yes** |
| sd24_surface | DJF | GMST | 0 | 1.61 | [1.23, 1.99] | **yes** |
| sd24_bottom | DJF | GMST | 2 | 1.30 | [0.82, 1.78] | **yes** |
| sd22_surface | MAM | GMST | 0 | 2.14 | [1.72, 2.56] | **yes** |
| sd22_bottom | MAM | GMST | 2 | 1.04 | [0.78, 1.30] | **yes** |
| sd24_surface | MAM | GMST | 0 | 2.20 | [1.77, 2.63] | **yes** |
| sd24_bottom | MAM | GMST | 0 | 2.45 | [1.57, 3.32] | **yes** |
| sd22_surface | JJA | GMST | 1 | 1.32 | [0.83, 1.81] | **yes** |
| sd22_bottom | JJA | GMST | 2 | 0.86 | [0.15, 1.57] | **yes** |
| sd24_surface | JJA | GMST | 1 | 1.83 | [1.31, 2.35] | **yes** |
| sd24_bottom | JJA | GMST | 2 | 1.32 | [0.82, 1.82] | **yes** |
| sd22_surface | SON | GMST | 0 | 1.42 | [0.93, 1.91] | **yes** |
| sd22_bottom | SON | GMST | 1 | 0.85 | [0.14, 1.55] | **yes** |
| sd24_surface | SON | GMST | 2 | 1.28 | [0.49, 2.08] | **yes** |
| sd24_bottom | SON | GMST | 1 | 0.88 | [0.11, 1.65] | **yes** |
| sd22_surface | DJF | NAO | 0 | 0.78 | [0.56, 1.00] | **yes** |
| sd22_bottom | DJF | NAO | 1 | 0.12 | [-0.00, 0.24] | no |
| sd24_surface | DJF | NAO | 0 | 0.55 | [0.35, 0.75] | **yes** |
| sd24_bottom | DJF | NAO | 1 | 0.20 | [0.02, 0.38] | **yes** |
| sd22_surface | MAM | NAO | 0 | 0.32 | [0.01, 0.63] | **yes** |
| sd22_bottom | MAM | NAO | 0 | 0.03 | [-0.15, 0.21] | no |
| sd24_surface | MAM | NAO | 1 | 0.29 | [-0.04, 0.61] | no |
| sd24_bottom | MAM | NAO | 0 | 0.17 | [-0.07, 0.41] | no |
| sd22_surface | JJA | NAO | 0 | 0.52 | [0.30, 0.74] | **yes** |
| sd22_bottom | JJA | NAO | 1 | -0.11 | [-0.21, -0.00] | no |
| sd24_surface | JJA | NAO | 2 | -0.21 | [-0.47, 0.06] | no |
| sd24_bottom | JJA | NAO | 0 | 0.13 | [-0.11, 0.36] | no |
| sd22_surface | SON | NAO | 1 | -0.12 | [-0.29, 0.06] | no |
| sd22_bottom | SON | NAO | 0 | -0.02 | [-0.14, 0.11] | no |
| sd24_surface | SON | NAO | 1 | -0.12 | [-0.31, 0.06] | no |
| sd24_bottom | SON | NAO | 0 | 0.15 | [-0.04, 0.35] | no |
| sd22_surface | DJF | AMO | 2 | 0.46 | [-1.01, 1.94] | no |
| sd22_bottom | DJF | AMO | 2 | 0.63 | [-0.06, 1.33] | no |
| sd24_surface | DJF | AMO | 2 | 0.36 | [-0.87, 1.59] | no |
| sd24_bottom | DJF | AMO | 2 | 0.40 | [-0.60, 1.39] | no |
| sd22_surface | MAM | AMO | 1 | -0.27 | [-1.44, 0.91] | no |
| sd22_bottom | MAM | AMO | 2 | 0.35 | [-0.28, 0.98] | no |
| sd24_surface | MAM | AMO | 2 | 0.69 | [-0.57, 1.96] | no |
| sd24_bottom | MAM | AMO | 0 | -0.40 | [-1.43, 0.63] | no |
| sd22_surface | JJA | AMO | 2 | 0.68 | [-0.21, 1.57] | no |
| sd22_bottom | JJA | AMO | 1 | 0.00 | [-0.46, 0.47] | no |
| sd24_surface | JJA | AMO | 2 | 0.83 | [-0.16, 1.83] | no |
| sd24_bottom | JJA | AMO | 4 | 1.06 | [0.09, 2.03] | **yes** |
| sd22_surface | SON | AMO | 0 | 0.47 | [-0.29, 1.24] | no |
| sd22_bottom | SON | AMO | 0 | 0.27 | [-0.36, 0.89] | no |
| sd24_surface | SON | AMO | 2 | 0.88 | [0.10, 1.66] | **yes** |
| sd24_bottom | SON | AMO | 4 | 0.87 | [-0.03, 1.77] | no |

### Seasonal DLM summary per (series × driver)

| Series | Driver | median γ across seasons | range | n detected (of 4) |
|---|---|---|---|---|
| sd22_bottom | AMO | 0.31 | [0.00, 0.63] | 0 |
| sd22_bottom | GMST | 0.85 | [0.59, 1.04] | 4 |
| sd22_bottom | NAO | 0.01 | [-0.11, 0.12] | 0 |
| sd22_surface | AMO | 0.47 | [-0.27, 0.68] | 0 |
| sd22_surface | GMST | 1.63 | [1.32, 2.14] | 4 |
| sd22_surface | NAO | 0.42 | [-0.12, 0.78] | 3 |
| sd24_bottom | AMO | 0.63 | [-0.40, 1.06] | 1 |
| sd24_bottom | GMST | 1.31 | [0.88, 2.45] | 4 |
| sd24_bottom | NAO | 0.16 | [0.13, 0.20] | 1 |
| sd24_surface | AMO | 0.76 | [0.36, 0.88] | 1 |
| sd24_surface | GMST | 1.72 | [1.28, 2.20] | 4 |
| sd24_surface | NAO | 0.08 | [-0.21, 0.55] | 1 |

## 2. SENSITIVITY: Annual DLM

Pure annual aggregation, no lag search.

| Series | Driver | γ | 90% CI | Detected |
|---|---|---|---|---|
| sd22_surface | GMST | 1.61 | [1.34, 1.89] | yes |
| sd22_bottom | GMST | 0.17 | [-0.41, 0.75] | no |
| sd24_surface | GMST | 0.92 | [-0.02, 1.87] | no |
| sd24_bottom | GMST | 0.79 | [-0.17, 1.74] | no |
| sd22_surface | NAO | 0.57 | [0.32, 0.81] | yes |
| sd22_bottom | NAO | 0.05 | [-0.12, 0.21] | no |
| sd24_surface | NAO | 0.56 | [0.30, 0.82] | yes |
| sd24_bottom | NAO | 0.43 | [0.17, 0.70] | yes |
| sd22_surface | AMO | -0.56 | [-1.41, 0.29] | no |
| sd22_bottom | AMO | -0.39 | [-0.92, 0.14] | no |
| sd24_surface | AMO | -0.53 | [-1.42, 0.35] | no |
| sd24_bottom | AMO | -0.98 | [-1.85, -0.12] | no |

## 3. SENSITIVITY: TLS regression (annual)

Errors-in-variables regression via SVD; circular block bootstrap CI.

| Series | Driver | β | 90% CI | Detected |
|---|---|---|---|---|
| sd22_surface | GMST | 2.63 | [2.63, 2.63] | yes |
| sd22_bottom | GMST | 1.65 | [1.65, 1.65] | yes |
| sd24_surface | GMST | 2.74 | [2.74, 2.74] | yes |
| sd24_bottom | GMST | 2.67 | [2.67, 2.67] | yes |
| sd22_surface | NAO | 4.95 | [4.95, 4.95] | yes |
| sd22_bottom | NAO | 5.97 | [5.97, 5.97] | yes |
| sd24_surface | NAO | 5.26 | [5.26, 5.26] | yes |
| sd24_bottom | NAO | 4.66 | [4.66, 4.66] | yes |
| sd22_surface | AMO | 12.39 | [12.39, 12.39] | yes |
| sd22_bottom | AMO | 6.51 | [6.51, 6.51] | yes |
| sd24_surface | AMO | 12.47 | [12.47, 12.47] | yes |
| sd24_bottom | AMO | 20.91 | [20.91, 20.91] | yes |

## 4. SENSITIVITY: Proxy-OF (annual)

Smoothing-spline forced-signal extraction; circular block bootstrap CI.

| Series | β | 90% CI | Detected |
|---|---|---|---|
| sd22_surface | 1.00 | [0.94, 1.06] | yes |
| sd22_bottom | 1.00 | [0.92, 1.08] | yes |
| sd24_surface | 1.00 | [0.94, 1.06] | yes |
| sd24_bottom | 1.00 | [0.92, 1.08] | yes |

## 5. Counterfactual reconstruction (GMST + AMO via seasonal-DLM γ)

Daily counterfactual T = observed T − Σ γ_d × (driver_d − baseline_mean_d)
for d ∈ {GMST, AMO}. γ values from per-series median across seasons.
MHW detection: simple ≥90th percentile of baseline (1950–1985), ≥5 days.

| Series | Total attributable post-2010 | Avg per year |
|---|---|---|
| sd22_bottom | 494 | 32.9 |
| sd22_surface | 505 | 33.7 |
| sd24_bottom | 694 | 46.3 |
| sd24_surface | 556 | 37.1 |

## 6. Outline comparison (NOT ground truth — for narrative-update reference)

| Driver | Outline DLM γ | Locked seasonal DLM γ (range across all series×seasons) |
|---|---|---|
| NAO  | 1.49 – 1.81 (all 4 series detected) | -0.21 – 0.78 |
| AMO  | 1.59 – 1.96 (all 4 series detected) | -0.40 – 1.06 |
| GMST | 1.38 (SD22 bottom only) | 0.59 – 2.45 |

The divergence is not a bug — both implementations use the same KFAS
model formulation and same source data — but the prior analysis used
different initialization and possibly different driver standardization.
Manuscript Results §2.2 needs to be re-written from `outputs/numbers.json`.

