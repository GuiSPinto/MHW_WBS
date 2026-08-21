# Time of Emergence Report

**Generated:** 2026-08-20 15:55:03 CEST

## 1. Primary baseline (1950–1985)

| Series | Season | ToE year | 90% CI | SNR (2015–2024) |
|---|---|---|---|---|
| sd22_surface | DJF | 2015 | [2003, 2019] | 2.99 |
| sd22_surface | JJA | _not emerged_ | — | 1.47 |
| sd22_surface | MAM | 2005 | [1991, 2019] | 2.88 |
| sd22_surface | SON | 2015 | [2009, 2018] | 2.91 |
| sd22_bottom | DJF | 2006 | [1998, 2015] | 3.54 |
| sd22_bottom | JJA | 2005 | [2001, 2018] | 3.20 |
| sd22_bottom | MAM | _not emerged_ | [2002, 2017] | 1.92 |
| sd22_bottom | SON | 2016 | [2014, 2017] | 5.02 |
| sd24_surface | DJF | 2015 | [2008, 2018] | 2.82 |
| sd24_surface | JJA | 2018 | [2015, 2020] | 2.14 |
| sd24_surface | MAM | 2005 | [1990, 2019] | 3.26 |
| sd24_surface | SON | 2017 | [2013, 2020] | 2.31 |
| sd24_bottom | DJF | 2014 | [2002, 2016] | 3.08 |
| sd24_bottom | JJA | 2018 | [2016, 2020] | 2.02 |
| sd24_bottom | MAM | 2014 | [1989, 2018] | 3.28 |
| sd24_bottom | SON | 2019 | [2016, 2020] | 1.82 |

## 2. Baseline sensitivity

Median ToE shift (years) when changing baseline:

- Recent (1986–2010, NOT a valid ToE reference - see below): median shift = +2.0 years
- WMO standard (1961–1990): median shift = +1.0 years
- Conservative (1950–1980, restored): median shift = +0.0 years

## 3. Why 1986-2010 is not used as a ToE reference

It postdates the 1988 Great Baltic Regime Shift and contains several of the ToE
dates it would otherwise be used to detect (e.g. SD22 surface MAM 2005, SD22 bottom
DJF 2006 both fall inside it). It is retained only for the MHW detection climatology
and the shifting-baseline diagnostic (`outputs/tables/shifting_baseline_diagnostic.csv`).

## 4. Mu/sigma decoupling (mu: primary 1950-1985; sigma: recent 1986-2010)

- Sigma ratio (recent / primary): 0.82 – 1.60
- Series-season combinations whose ToE year changed: 10 / 16
- Emerged under this variant: 13 / 16

## 5. Baseline-length sensitivity (end year fixed at 1985)

| Length (yr) | Emerged | Sigma range |
|---|---|---|
| 36 | 14 / 16 | 0.34 – 0.75 |
| 30 | 14 / 16 | 0.34 – 0.80 |
| 20 | 15 / 16 | 0.33 – 0.77 |

## 6. Headline counts

- Series-season combinations emerged (primary): 14 / 16
- ToE year range (primary): 2005 – 2019
- SNR range (primary): 1.47 – 5.02
