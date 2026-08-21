# Data QC Report

**Generated:** 2026-07-24 12:29:23 CEST

## 1. Canonical data sources

Authoritative source files identified during the Phase 1 audit:

| Canonical role | Source file | Folder |
|---|---|---|
| drivers_gmst_nao_amo | ClimateDrivers_GMST_AMO_NAO_1950_2024_long_CLEAN.csv | consolidated_optimal_fingerprinting_temperature |
| temperature_4series | mhw_temp_climate_att_analysis_daily.csv | consolidated_optimal_fingerprinting_temperature |

## 2. QC checks per series

### sd22_bottom — PASS

| Check | Passed | Value | Threshold | Message |
|---|---|---|---|---|
| range | yes | 0 | 0 values outside [-2, 30] degC | 0 temperature values outside [-2, 30] degC |
| continuity | yes | 1 | max gap <= 30 days | longest consecutive-missing gap = 1 days |
| coverage | yes | 27394 | exactly 27394 daily rows | 27394 rows (expected 27394) |
| duplicates | yes | 0 | 0 duplicated dates | 0 duplicated dates |

### sd22_surface — PASS

| Check | Passed | Value | Threshold | Message |
|---|---|---|---|---|
| range | yes | 0 | 0 values outside [-2, 30] degC | 0 temperature values outside [-2, 30] degC |
| continuity | yes | 1 | max gap <= 30 days | longest consecutive-missing gap = 1 days |
| coverage | yes | 27394 | exactly 27394 daily rows | 27394 rows (expected 27394) |
| duplicates | yes | 0 | 0 duplicated dates | 0 duplicated dates |

### sd24_bottom — PASS

| Check | Passed | Value | Threshold | Message |
|---|---|---|---|---|
| range | yes | 0 | 0 values outside [-2, 30] degC | 0 temperature values outside [-2, 30] degC |
| continuity | yes | 1 | max gap <= 30 days | longest consecutive-missing gap = 1 days |
| coverage | yes | 27394 | exactly 27394 daily rows | 27394 rows (expected 27394) |
| duplicates | yes | 0 | 0 duplicated dates | 0 duplicated dates |

### sd24_surface — PASS

| Check | Passed | Value | Threshold | Message |
|---|---|---|---|---|
| range | yes | 0 | 0 values outside [-2, 30] degC | 0 temperature values outside [-2, 30] degC |
| continuity | yes | 1 | max gap <= 30 days | longest consecutive-missing gap = 1 days |
| coverage | yes | 27394 | exactly 27394 daily rows | 27394 rows (expected 27394) |
| duplicates | yes | 0 | 0 duplicated dates | 0 duplicated dates |

## 3. Sign-off

Christian reviews this report and signs off on Phase 1 lock by appending:

```
Phase 1 Data Lock approved: <YYYY-MM-DD>
```
