# Changepoint Detection Report

**Generated:** 2026-04-25 09:57:04 CEST

## 1. Methods

- **PELT** (changepoint::cpt.meanvar, MBIC penalty, min segment 5 years) — primary
- **Bai-Perron** (strucchange::breakpoints) — structural-break validation

## 2. Per series-season changepoints

### sd22_bottom.DJF

| Method | Changepoints (years) | N |
|---|---|---|
| pelt | 1985 | 2 |
| pelt | 2017 | 2 |
| bai_perron | 1985 | 2 |
| bai_perron | 2017 | 2 |

### sd22_surface.DJF

| Method | Changepoints (years) | N |
|---|---|---|
| pelt | 1987 | 1 |
| bai_perron | 1987 | 2 |
| bai_perron | 2013 | 2 |

### sd24_bottom.DJF

| Method | Changepoints (years) | N |
|---|---|---|
| pelt | 1987 | 1 |
| bai_perron | 1987 | 2 |
| bai_perron | 2013 | 2 |

### sd24_surface.DJF

| Method | Changepoints (years) | N |
|---|---|---|
| pelt | 1972 | 2 |
| pelt | 2013 | 2 |
| bai_perron | 1987 | 2 |
| bai_perron | 2013 | 2 |

### sd22_bottom.JJA

| Method | Changepoints (years) | N |
|---|---|---|
| pelt | 1989 | 2 |
| pelt | 2016 | 2 |
| bai_perron | 1989 | 2 |
| bai_perron | 2016 | 2 |

### sd22_surface.JJA

| Method | Changepoints (years) | N |
|---|---|---|
| bai_perron | 2000 | 1 |

### sd24_bottom.JJA

| Method | Changepoints (years) | N |
|---|---|---|
| bai_perron | 1989 | 1 |

### sd24_surface.JJA

| Method | Changepoints (years) | N |
|---|---|---|
| pelt | 1998 | 1 |
| bai_perron | 1998 | 1 |

### sd22_bottom.MAM

| Method | Changepoints (years) | N |
|---|---|---|
| pelt | 1996 | 1 |
| bai_perron | 1997 | 1 |

### sd22_surface.MAM

| Method | Changepoints (years) | N |
|---|---|---|
| pelt | 1987 | 1 |
| bai_perron | 1987 | 1 |

### sd24_bottom.MAM

| Method | Changepoints (years) | N |
|---|---|---|
| pelt | 1987 | 1 |
| bai_perron | 1987 | 2 |
| bai_perron | 2013 | 2 |

### sd24_surface.MAM

| Method | Changepoints (years) | N |
|---|---|---|
| pelt | 1987 | 1 |
| bai_perron | 1987 | 1 |

### sd22_bottom.SON

| Method | Changepoints (years) | N |
|---|---|---|
| pelt | 2015 | 1 |
| bai_perron | 2014 | 2 |
| bai_perron | 2019 | 2 |

### sd22_surface.SON

| Method | Changepoints (years) | N |
|---|---|---|
| pelt | 2012 | 1 |
| bai_perron | 1998 | 2 |
| bai_perron | 2013 | 2 |

### sd24_bottom.SON

| Method | Changepoints (years) | N |
|---|---|---|
| pelt | 2017 | 1 |
| bai_perron | 2013 | 1 |

### sd24_surface.SON

| Method | Changepoints (years) | N |
|---|---|---|
| pelt | 2012 | 1 |
| bai_perron | 1998 | 2 |
| bai_perron | 2013 | 2 |

## 3. Consensus changepoints (PELT ∩ Bai-Perron, ±2 yr)

| Series | Season | Consensus CP years |
|---|---|---|
| sd22_bottom | DJF | 1985, 2017 |
| sd22_surface | DJF | 1987 |
| sd24_bottom | DJF | 1987 |
| sd24_surface | DJF | 2013 |
| sd22_bottom | JJA | 1989, 2016 |
| sd22_surface | JJA | _none_ |
| sd24_bottom | JJA | _none_ |
| sd24_surface | JJA | 1998 |
| sd22_bottom | MAM | 1996 |
| sd22_surface | MAM | 1987 |
| sd24_bottom | MAM | 1987 |
| sd24_surface | MAM | 1987 |
| sd22_bottom | SON | 2014 |
| sd22_surface | SON | 2012 |
| sd24_bottom | SON | _none_ |
| sd24_surface | SON | 2012 |

## 4. Baseline justification

Consensus changepoints concentrated in 1985–1990 across multiple series-seasons
support the choice of **1950–1985** as the primary pre-shift baseline,
ending before the 1988 Great Baltic Regime Shift (Möllmann et al. 2009).
Sensitivity analyses retain 1950–1980 (conservative) and 1961–1990 (WMO standard).
