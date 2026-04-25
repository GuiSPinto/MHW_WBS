# Anthropogenic warming has driven marine heatwaves in the Western Baltic Sea beyond historical precedent

**Authors:** [Gui Surname¹ — lead], [Christian Möllmann¹ — senior], [co-authors TBD]

**Affiliations:**
1. Institute of Marine Ecosystem and Fishery Science, Universität Hamburg, Germany.

**Corresponding author:** Christian Möllmann (cmo7691@googlemail.com)

---

## Abstract

Marine heatwaves (MHWs) reshape coastal ecosystems, yet attribution in semi-enclosed seas with complex hydrography remains scarce. Here we present an integrated detection-and-attribution framework for the Western Baltic Sea spanning 75 years (1950–2024) of daily *in situ* temperature observations across two ICES subdivisions (SD22, SD24) and two depths (surface, bottom). The forced warming signal has permanently emerged above natural variability in {{num:toe.primary.n_emerged}} of {{num:toe.primary.n_total}} series–season combinations, with Time of Emergence between {{num:toe.primary.range_min}} and {{num:toe.primary.range_max}}, with signal-to-noise ratios reaching {{num:snr.primary.range_max}}. State-space dynamic linear modelling identifies coherent multi-driver forcing from global anthropogenic warming, the North Atlantic Oscillation, and the Atlantic Multidecadal Oscillation. Probabilistic attribution shows that exceedance of the historical 90th-percentile threshold is now {{num:probabilistic.pr.range_min}}–{{num:probabilistic.pr.range_max}} times more likely than in the 1950–1970 reference period (FAR {{num:probabilistic.far.range_min}}–{{num:probabilistic.far.range_max}}), and post-emergence MHW events have lengthened by up to {{num:mhw.sd22_bottom.duration_change_pct}}%. Event attribution for the deepest, ecologically critical SD22 bottom water shows that severe cumulative-intensity exceedances (E2 ≥ 150 °C-days) now occur with a probability ratio of {{num:event_attribution.headline.pr}} (FAR = {{num:event_attribution.headline.far}}) relative to a counterfactual without the secular warming trend. These findings demonstrate that the Western Baltic has crossed a climate threshold where MHWs of historically unprecedented magnitude have become the new normal.

---

## 1. Introduction

### 1.1 Marine heatwaves as a global climate-impact channel

Marine heatwaves are discrete, prolonged anomalously warm-water events that cause mass mortality, drive habitat loss, trigger regime shifts in benthic communities, and disrupt commercial fisheries¹. Globally, MHW frequency, duration, and cumulative intensity have risen sharply over the satellite era², ³, and recent extreme events in the North Pacific, Tasman Sea, and Mediterranean have catalysed both ecological devastation and rapid methodological development in the attribution literature.

### 1.2 The Western Baltic Sea as a sentinel system

The Western Baltic — comprising ICES Subdivisions 22 (Belt Sea, with comparatively strong Atlantic exchange) and 24 (Arkona Basin, with stronger continental influence) — is among the fastest-warming marine regions on Earth⁴. Its shallow bathymetry, restricted exchange with the North Sea, and pronounced winter–summer stratification make it both ecologically vulnerable and analytically tractable: long, high-quality, depth-resolved daily temperature records are available, and thermal forcing covaries with well-characterised external climate drivers (global mean surface temperature, GMST; North Atlantic Oscillation, NAO; Atlantic Multidecadal Oscillation, AMO). Western Baltic stocks of cod, herring, and flatfish are at historically low abundance and are particularly sensitive to bottom-water warming and prolonged thermal stress during early life stages⁵.

### 1.3 The attribution gap for semi-enclosed seas

Most marine MHW attribution work has focused on open-ocean SST gridded products⁶. Semi-enclosed seas with mixed continental–oceanic forcing remain underrepresented in formal detection-and-attribution (D&A) frameworks. No published work has integrated time-of-emergence, multi-driver fingerprinting, probabilistic and event-scale attribution, and extreme-value analysis into a single coherent framework for the Baltic. This integration is needed both for scientific completeness — the five questions interlock — and because regional management actions (fisheries quotas, marine spatial planning) depend on attribution statements that hold up under reviewer scrutiny.

### 1.4 Study design

We present a five-layer cascade applied to four temperature time series (SD22 surface and bottom, SD24 surface and bottom) at daily resolution from 1950 to 2024 (n = {{num:toe.primary.n_total}} series–season combinations). The cascade asks: (1) When did the forced signal emerge from natural variability? (2) Which external drivers explain the forced signal? (3) How have MHW probability, frequency, duration, and intensity changed? (4) For specific severe events, what fraction is anthropogenically forced? (5) How unprecedented are the recent extremes under stationary versus non-stationary extreme-value models? Each layer uses methods established in the literature, but their integration in a fully reproducible canonical pipeline (`renv` for R packages, `targets` for the orchestration DAG, `numbers.json` for manuscript-text integrity) is methodologically novel.

---

## 2. Results

### 2.1 The forced warming signal has emerged across the Western Baltic

Time-of-emergence analysis following Hawkins and Sutton⁷ (LOWESS smoother, *f* = 0.15; 2σ baseline-noise threshold; 5-year persistence; 1950–1985 primary baseline) detects permanent emergence of the forced warming signal in {{num:toe.primary.n_emerged}} of {{num:toe.primary.n_total}} series–season combinations, with the central ToE estimates spanning {{num:toe.primary.range_min}}–{{num:toe.primary.range_max}} (Fig 1a). The earliest emergence occurs in SD22 bottom JJA at {{num:toe.primary.sd22_bottom.jja.year}} (90% CI [{{num:toe.primary.sd22_bottom.jja.ci_lower}}, {{num:toe.primary.sd22_bottom.jja.ci_upper}}]) and in SD22 surface MAM at {{num:toe.primary.sd22_surface.mam.year}} ([{{num:toe.primary.sd22_surface.mam.ci_lower}}, {{num:toe.primary.sd22_surface.mam.ci_upper}}]); the latest is SD24 bottom SON at {{num:toe.primary.sd24_bottom.son.year}} ([{{num:toe.primary.sd24_bottom.son.ci_lower}}, {{num:toe.primary.sd24_bottom.son.ci_upper}}]). Two combinations remain non-emerged under our 2σ persistence rule (SD22 surface JJA, SD22 bottom MAM), both of which sit just below threshold (SNR = {{num:toe.primary.sd22_surface.jja.snr}} and {{num:toe.primary.sd22_bottom.mam.snr}}). Recent-window (2015–2024) signal-to-noise ratios range from {{num:snr.primary.range_min}} to {{num:snr.primary.range_max}}, with the strongest emergence in SD22 bottom SON (SNR = {{num:toe.primary.sd22_bottom.son.snr}}). Sensitivity analysis across three baselines (1950–1985 primary, 1950–1980 conservative, 1961–1990 WMO standard) confirms the timing is robust to baseline choice (Fig 1d). PELT and Bai-Perron changepoint detection on seasonal means converge on consensus changepoints clustered around 1985–1989 across multiple series–season combinations, supporting the choice of the 1950–1985 primary baseline as ending before the 1988 Great Baltic Regime Shift⁸.

![Figure 1. Time of Emergence across the Western Baltic Sea (1950–2024). a, ToE-year heatmap; b, LOWESS signal + 2σ envelope (SD22 bottom JJA); c, SNR per series-season; d, baseline-sensitivity comparison.](../outputs/figures/main/fig_01_toe.png)

**Table 1.** Time of Emergence per series and season under the 1950–1985 primary baseline (year, 90% bootstrap CI, signal-to-noise ratio).

{{table:toe_results_primary.csv|cols=series_id,season,toe_year,ci_lower,ci_upper,snr|digits=2}}

### 2.2 Anthropogenic warming and the AMO/NAO modulate the signal

We decompose the forced signal using a state-space dynamic linear model (DLM, KFAS implementation⁹) with a random-walk latent level plus a regression coefficient γ on each external driver, fitted separately per (series × season × driver) with an optimal lag selected from the lag grid. The DLM separates confounded slow trends — absorbed into the latent level — from driver-specific concurrent variability, providing a more conservative attribution than a direct regression. Total Least Squares regression and proxy optimal fingerprinting are reported as complementary sensitivities (Extended Data; see Fingerprinting Report). For NAO, the DLM detects significant scaling factors (γ > 0; 90% CI excludes zero) in multiple seasons across all four series, with γ ranging {{num:fp.dlm_seasonal.nao.range_min}}–{{num:fp.dlm_seasonal.nao.range_max}} ({{num:fp.dlm_seasonal.nao.n_detected}} of {{num:fp.dlm_seasonal.nao.n_total}} series–season combinations detected). AMO γ ranges {{num:fp.dlm_seasonal.amo.range_min}}–{{num:fp.dlm_seasonal.amo.range_max}} ({{num:fp.dlm_seasonal.amo.n_detected}}/{{num:fp.dlm_seasonal.amo.n_total}}). GMST is largely absorbed into the random-walk level — by construction in the DLM — and γ ranges {{num:fp.dlm_seasonal.gmst.range_min}}–{{num:fp.dlm_seasonal.gmst.range_max}} ({{num:fp.dlm_seasonal.gmst.n_detected}}/{{num:fp.dlm_seasonal.gmst.n_total}} detected), consistent with GMST acting as the dominant background trend rather than a year-to-year modulator.

A counterfactual reconstruction removes the GMST and AMO contributions from each daily series using the median seasonal-DLM γ values (Fig 2c–d; sensitivity using GMST only in Extended Data). The reconstruction shows clearly elevated MHW frequency in the observed relative to the counterfactual climate from the late 1990s onward, with attributable MHW days per year reaching {{num:counterfactual.attributable_mhw_days_post2010.range_min}}–{{num:counterfactual.attributable_mhw_days_post2010.range_max}} cumulative days per series in the post-2010 period.

![Figure 2. Detection–attribution via state-space DLM and counterfactual reconstruction. a, Median DLM γ per series×driver; b, per-(series×season×driver) γ heatmap; c, annual attributable MHW days/yr per series; d, observed vs counterfactual MHW days/yr (mean across series).](../outputs/figures/main/fig_02_fingerprinting.png)

**Table 2.** Seasonal DLM γ summary per (series × driver): median across the four seasons with min–max range and number of seasons detected (90% CI excludes zero).

{{table:fingerprinting_dlm_seasonal_summary.csv|cols=series_id,driver,gamma_median_seasons,gamma_min_seasons,gamma_max_seasons,n_detected_seasons|digits=3}}

### 2.3 MHW risk has shifted dramatically since emergence

Probabilistic attribution following Stott *et al.*¹⁰ (1950–1970 reference, 2010–2024 current period, 90th percentile of reference) yields probability ratios of {{num:probabilistic.pr.range_min}}–{{num:probabilistic.pr.range_max}} and Fraction of Attributable Risk values of {{num:probabilistic.far.range_min}}–{{num:probabilistic.far.range_max}} across the four series (Fig 3a). Kolmogorov–Smirnov tests reject distributional equivalence between reference and current periods at p < 10⁻⁷⁰ for every series, indicating that the shift is statistically robust. Comparing MHW events detected via the Hobday *et al.*¹¹ hierarchical definition before and after each series-specific median ToE year, the post-emergence rate of MHW events per year is consistently elevated (risk ratios {{num:mhw.sd22_surface.risk_ratio}}–{{num:mhw.sd24_surface.risk_ratio}} across series), with FAR {{num:mhw.sd24_bottom.far}}–{{num:mhw.sd24_surface.far}}. The most striking changes are in event duration: mean MHW duration has increased by {{num:mhw.sd22_surface.duration_change_pct}}–{{num:mhw.sd22_bottom.duration_change_pct}}% across series, with bottom waters showing the largest relative changes (Fig 3c). Generalised extreme value analysis on annual maximum seasonal anomalies confirms that the upper tail of the temperature distribution has lengthened: 1000-year return levels for seasonal anomalies range across series and seasons, with both surface and bottom layers showing post-emergence values that match or exceed the GEV 1000-year return level under stationary assumptions (Fig 3d).

![Figure 3. Probabilistic and event-rate attribution of MHW risk shift. a, PR per series with 90% bootstrap CI; b, pre/post-ToE MHW event rate per series; c, MHW duration distribution pre vs post-ToE (violins, log y-axis); d, GEV return-level curves per (series × season).](../outputs/figures/main/fig_03_mhw_risk.png)

**Table 3.** MHW pre/post-ToE attribution per series: median ToE year, event counts, risk ratio, FAR, and mean-duration change.

{{table:mhw_pre_post_toe.csv|cols=series_id,toe_year,n_events_pre,n_events_post,risk_ratio,far,mean_duration_pre,mean_duration_post,duration_change_pct|digits=2}}

### 2.4 Severe cumulative MHW events are anthropogenically forced

We applied the conditional event attribution framework of Shepherd¹² and Philip *et al.*¹³ to annual cumulative MHW intensity (E2, °C-days). A generalised additive model with smooth s(year, *k* = 8) and REML fits the secular trend in E2; de-forced residuals plus the 1982–2000 mean form the counterfactual time series. For SD22 bottom water — the headline series of ecological concern because deep-water MHWs interact with the Baltic's bottom-oxygen problem — the probability ratio for E2 ≥ 150 °C-days in the 2014–2024 factual period is PR = {{num:event_attribution.headline.pr}} (95% bootstrap CI [{{num:event_attribution.sd22_bottom.e2_150.pr_ci_lower}}, {{num:event_attribution.sd22_bottom.e2_150.pr_ci_upper}}]), with FAR = {{num:event_attribution.headline.far}} ([{{num:event_attribution.sd22_bottom.e2_150.far_ci_lower}}, {{num:event_attribution.sd22_bottom.e2_150.far_ci_upper}}]; Fig 4d). Threshold-sensitivity analysis across E2 = 60–200 °C-days confirms that the attribution signal is robust to the choice of intensity threshold (Fig 4b–c).

![Figure 4. Event attribution via GAM de-forcing for severe cumulative-intensity events. a, SD22 bottom annual cumulative MHW intensity, GAM trend, and de-forced counterfactual; b, PR(threshold) per series with 95% bootstrap CI; c, FAR(threshold); d, headline lollipop at E2 = 150 °C-days.](../outputs/figures/main/fig_04_event_attribution.png)

**Table 4.** Event attribution at E2 = 150 °C-days per series: factual exceedance count, counterfactual count, PR, FAR (with 95% bootstrap CIs).

{{table:event_attribution_main.csv|cols=series_id,n,x_factual,x_counterfactual,pr,pr_ci_lower,pr_ci_upper,far,far_ci_lower,far_ci_upper|digits=2}}

### 2.5 Record-shattering extremes under non-stationary EVA

We classify each season-year against return levels derived from a non-stationary GEV with linearly time-varying location parameter μ(t) = μ₀ + μ₁·t, following Fischer *et al.*¹⁴ Under this non-stationary classification, recent annual maxima are evaluated against an elevated reference, providing a methodologically conservative estimate of "record-shattering" events (those exceeding the 1000-year return level under the time-varying GEV). Across all four series and four seasons, {{num:eva.record_shattering.total}} record-shattering event(s) are identified under the non-stationary classification (Fig 5a). The non-stationary GEV provides significantly improved fit over the stationary baseline for several series–season combinations (positive μ₁ slope; Fig 5b), confirming that the extreme-value distribution itself is shifting, not merely the central tendency. Under the alternative stationary classification (Extended Data) the record-shattering count is substantially higher, but is methodologically inconsistent with the rest of the cascade, which rejects stationarity at multiple levels.

![Figure 5. Record-shattering extremes under non-stationary GEV. a, Classification tile plot (series × season × year); b, non-stationary GEV location-parameter slope μ₁ per (series × season); c, SD22 bottom JJA annual maximum anomaly with time-varying 1000-year return level (red dashed); d, per-(series × season) record-shattering count.](../outputs/figures/main/fig_05_record_shattering.png)

**Table 5.** Non-stationary GEV fit per (series × season): location-parameter slope μ₁, likelihood-ratio p-value vs stationary, AIC for both models.

{{table:eva_nonstationary.csv|cols=series_id,season,mu_slope,p_lrt,aic_stationary,aic_ns|digits=3}}

---

## 3. Discussion

### 3.1 The Western Baltic as a climate-change hotspot

The convergence of the five attribution layers presents an internally consistent picture: the forced warming signal has permanently emerged in nearly all series–season combinations ({{num:toe.primary.n_emerged}}/{{num:toe.primary.n_total}}), is detectable in fingerprints of NAO and AMO (and absorbed into the secular trend by GMST), has shifted the temperature distribution by a factor of {{num:probabilistic.pr.range_min}}–{{num:probabilistic.pr.range_max}}× at the 90th percentile, has nearly doubled or tripled MHW duration in bottom waters, and has produced cumulative-intensity events whose anthropogenic attribution is robust to threshold choice. The bottom-water early-emergence pattern (SD22 bottom JJA emerging at {{num:toe.primary.sd22_bottom.jja.year}}, SNR up to {{num:toe.primary.sd22_bottom.son.snr}} in SON) is particularly striking: the deepest refugial habitats — historically buffered by stratification and slow heat penetration — have lost their climate buffer earliest.

### 3.2 From shifted baselines to shattered records

The choice between stationary and non-stationary classification of "record-shattering" events is not a methodological detail; it is a substantive scientific position. A stationary classification asks: *under the climate of the past, how unusual is today?* A non-stationary classification asks: *given that the climate is changing, are today's extremes outpacing the trend itself?* We adopt the latter because the rest of the cascade — emergence, attribution, distribution shift — rejects stationarity. Our {{num:eva.record_shattering.total}} non-stationary record-shattering event(s) are therefore a strict, time-aware count: they are events that exceed even the elevated 1000-year return level appropriate to their year. A stationary count (Extended Data) is much higher, but conflates the trend with the residual extremes.

### 3.3 Methodological notes on multi-method D&A

Three independent fingerprinting methods (DLM, TLS, proxy-OF) produce systematically different scaling factors when applied to the same data: TLS finds large AMO scaling because AMO variance is small relative to Baltic temperature variance; proxy-OF detects unconditional warming; DLM separates concurrent driver variability from secular trend (absorbed into a latent random walk). We adopt DLM as the headline because it makes the trend–driver decomposition explicit. The associated counterfactual reconstruction — driver contribution removed via DLM γ — is a methodologically direct way to compute attributable MHW burden without requiring a coupled-model ensemble. Reviewers used to coupled-model attribution may prefer the latter; our observational framework provides empirical attribution that is complementary to model-based work and especially appropriate for data-rich, model-poor regional seas.

### 3.4 Ecological implications

The post-emergence near-tripling of MHW duration in bottom waters (up to +{{num:mhw.sd22_bottom.duration_change_pct}}% in SD22 bottom) is ecologically consequential. Western Baltic cod populations are at historically low abundance, and bottom-water MHWs interact compoundingly with chronic deoxygenation: warmer water holds less oxygen, and metabolic demand increases with temperature. Spring (MAM) temperature anomalies coincide with critical larval development windows for multiple commercial species. The depth-dependence of warming — bottom emerging earlier than surface in SD22 — suggests that monitoring programmes focused on sea-surface temperature systematically underestimate the timing and severity of climate impacts in the deep, ecologically critical layers.

### 3.5 Limitations and outlook

(i) The four temperature series are spatial averages over ICES subdivisions; finer-scale heterogeneity requires high-resolution modelling. (ii) Our framework provides empirical attribution to observed external drivers, not to specific emission pathways; the latter would require coupled-model ensembles. (iii) Compound extremes (MHW × deoxygenation × salinity anomalies) deserve integrated multi-stressor analysis, and (iv) extension to biological response variables (recruitment, growth, distribution shifts) would close the climate-to-ecosystem-impact chain.

---

## Methods

### Data

Daily mean water temperatures for ICES Subdivisions 22 and 24, surface and bottom layers, 1950-01-01 to 2024-12-31 (n = 27,394 daily values per series). The four series and three driver indices (GMST, NAO, AMO) are written into a canonical data layer (`data/raw/`) with provenance documented in `outputs/tables/data_provenance.csv` and quality-control results in `outputs/reports/data_qc_report.md` (range -2 to 30 °C; max consecutive missing day-gap ≤ 1 day in all series; full daily coverage).

### Time of Emergence

For each (series × season × baseline) combination, seasonal means require ≥60% calendar-day completeness; the LOWESS-smoothed signal (*f* = 0.15) is compared against 2σ of the LOWESS-residual variability during the baseline window, requiring ≥5 consecutive years of exceedance for emergence. Bootstrap 90% confidence intervals come from a 5-year block bootstrap of residuals (n = 1000). Three baselines tested: 1950–1985 (primary, informed by changepoint analysis), 1950–1980 (conservative), 1961–1990 (WMO standard).

### Changepoint analysis

PELT changepoint detection (`changepoint::cpt.meanvar`, MBIC penalty, minimum segment length 5 years) and Bai–Perron structural-break detection (`strucchange::breakpoints`) are applied to seasonal means. Consensus changepoints are years detected by both methods within ±2 years.

### Fingerprinting

We use a state-space DLM (`KFAS`): y_t = α_t + γ x_t + ε_t with α_t = α_{t-1} + η_t (random-walk latent level, Q for the regression coefficient set to zero so γ is constant in time). Maximum-likelihood parameter estimation via the Kalman filter and smoother. For seasonal analysis, the regression is fitted separately for each (series × season × driver) over a lag grid (NAO 0–2 years, AMO 0–5 years), with the lag minimising RMSE selected. Per-(series × driver) headline γ is the median of the four seasonal γ values. Total Least Squares (errors-in-variables via SVD) and proxy optimal fingerprinting (smoothing-spline forced signal, circular block bootstrap CI) are reported as Extended Data sensitivities.

### Counterfactual reconstruction

Daily counterfactual temperature: T_cf(t) = T_obs(t) − Σ_d γ_d · (driver_d(t) − μ_d), where d ∈ {GMST, AMO}, γ_d is the per-series median seasonal DLM coefficient, monthly drivers are linearly interpolated to daily resolution, and μ_d is the mean of driver d over the 1950–1985 baseline. MHWs detected on both observed and counterfactual series via simplified Hobday et al. (2016) thresholds, and the difference in MHW days per year defines attributable MHW burden.

### Probabilistic attribution

PR = P_1/P_0 for exceedance of the 90th percentile of the 1950–1970 daily-temperature distribution; P_0 = baseline exceedance probability, P_1 = current (2010–2024) exceedance probability. FAR = 1 − 1/PR. Bootstrap (n = 10,000) confidence intervals from independent resampling of reference and current daily values. Kolmogorov–Smirnov tests assess full-distribution shift.

### MHW detection and pre/post-ToE attribution

MHWs detected with the Hobday *et al.* (2016, 2018) hierarchical definition via the `heatwaveR` R package: ≥5 consecutive days exceeding the day-of-year 90th percentile (11-day window) of the 1950–1980 climatology. Pre/post-ToE comparison uses the median ToE year per series; risk ratios = (events_post / years_post) / (events_pre / years_pre).

### Event attribution

Annual cumulative MHW intensity E2 (°C-days) per series; secular trend via GAM with smooth s(year, *k* = 8), REML method (`mgcv`); de-forced E2 = 1982–2000 mean + GAM residuals. PR and FAR for E2 exceedance at threshold values 60–200 °C-days (step 10), bootstrap n = 5000, with Haldane–Anscombe continuity correction. Headline result: SD22 bottom at E2 = 150 °C-days.

### Extreme value analysis and record-shattering classification

Annual maximum seasonal anomaly per (series × season) fitted to GEV via maximum likelihood (`extRemes::fevd`); return levels for periods 10, 50, 100, 500, 1000 years. Non-stationary GEV with location.fun ~ year compared to stationary via likelihood-ratio test. Classification: *normal* (annual max < 10-yr return level), *record-breaking* (exceeds prior cumulative max), *record-shattering* (exceeds 1000-yr return level under the non-stationary GEV).

### Reproducibility

The complete pipeline lives at <https://github.com/USERNAME/ncc_pipeline> (DOI to be minted at submission via Zenodo). Run: `R -e "renv::restore(); targets::tar_make()"`. R version 4.5.3, package versions in `renv.lock`, random seed 20260424, `targets` orchestrator visualised in `outputs/reports/pipeline_dag.html`. All numbers in this manuscript are auto-injected from `outputs/numbers.json` via `R/inject_numbers.R`.

---

## Data and code availability

**Data:** Daily Western Baltic temperature observations and harmonised driver indices (GMST, NAO, AMO) are deposited at [PANGAEA / institutional repository — TBD] with DOI [TBD]. The canonical data layer is also available in the public GitHub repository (see Code).

**Code:** Full analysis pipeline at <https://github.com/USERNAME/ncc_pipeline> (Zenodo DOI to be minted at submission). Single command — `R -e "renv::restore(); targets::tar_make()"` — reproduces every number, table, and figure in this manuscript.

---

## Author contributions (CRediT)

- **Conceptualisation:** [Lead], CM
- **Methodology:** [Lead], CM
- **Software / formal analysis:** [Lead]
- **Data curation:** [Lead]
- **Visualisation:** [Lead]
- **Writing — original draft:** [Lead]
- **Writing — review & editing:** all authors
- **Supervision:** CM

---

## References (numbered, NCC house style)

1. Smale, D. A. *et al.* Marine heatwaves threaten global biodiversity and the provision of ecosystem services. *Nat. Clim. Change* **9**, 306–312 (2019).
2. Oliver, E. C. J. *et al.* Longer and more frequent marine heatwaves over the past century. *Nat. Commun.* **9**, 1324 (2018).
3. Oliver, E. C. J. *et al.* Marine heatwaves. *Annu. Rev. Mar. Sci.* **13**, 313–342 (2021).
4. Belkin, I. M. Rapid warming of large marine ecosystems. *Prog. Oceanogr.* **81**, 207–213 (2009).
5. Voss, R. *et al.* Ecological–economic sustainability of the Baltic cod fisheries under ocean warming and acidification. *J. Environ. Manage.* **238**, 110–120 (2019).
6. Laufkötter, C. *et al.* High-impact marine heatwaves attributable to human-induced global warming. *Science* **369**, 1621–1625 (2020).
7. Hawkins, E. & Sutton, R. Time of emergence of climate signals. *Geophys. Res. Lett.* **39**, L01702 (2012).
8. Möllmann, C. *et al.* Reorganization of a large marine ecosystem due to atmospheric and anthropogenic pressure: a discontinuous regime shift in the Central Baltic Sea. *Glob. Change Biol.* **15**, 1377–1393 (2009).
9. Helske, J. KFAS: Exponential Family State Space Models in R. *J. Stat. Softw.* **78**, 1–39 (2017).
10. Stott, P. A. *et al.* Human contribution to the European heatwave of 2003. *Nature* **432**, 610–614 (2004).
11. Hobday, A. J. *et al.* A hierarchical approach to defining marine heatwaves. *Prog. Oceanogr.* **141**, 227–238 (2016).
12. Shepherd, T. G. *et al.* Storylines: an alternative approach to representing uncertainty in physical aspects of climate change. *Clim. Change* **151**, 555–571 (2018).
13. Philip, S. Y. *et al.* A protocol for probabilistic extreme event attribution analyses. *Adv. Stat. Climatol. Meteorol. Oceanogr.* **6**, 177–203 (2020).
14. Fischer, E. M. *et al.* Increasing probability of record-shattering climate extremes. *Nat. Clim. Change* **11**, 689–695 (2021).

---

## Figure legends

**Figure 1 | Time of Emergence across the Western Baltic.** **a**, ToE-year heatmap (series × season) under the 1950–1985 primary baseline; "n.e." indicates not emerged under the 2σ persistence rule. **b**, Representative LOWESS signal extraction for SD22 bottom JJA showing observed seasonal means (grey points), smoothed signal (orange line), 2σ emergence threshold (red dashed), and detected ToE year (red vertical). **c**, Signal-to-noise ratio (2015–2024 mean signal anomaly / baseline σ) per series–season; horizontal dashed line at SNR = 2. **d**, Sensitivity of ToE year to baseline choice across the three baselines tested.

**Figure 2 | Detection–attribution via state-space DLM and counterfactual reconstruction.** **a**, Median DLM γ per (series × driver) across the four seasons (point) with min–max range (bars); zero reference dashed. **b**, Per-(series × season × driver) γ heatmap; diverging palette centred on zero. **c**, Annual attributable MHW days per series (raw + LOESS smooth) from counterfactual reconstruction with GMST and AMO removed via seasonal DLM γ. **d**, Mean MHW days per year across the four series in the observed (red) and counterfactual (grey) climates.

**Figure 3 | Probabilistic and event-rate attribution of MHW risk shift.** **a**, Probability ratio (90th-percentile exceedance, 1950–1970 vs 2010–2024) per series with 90% bootstrap CI; PR = 1 reference dashed. **b**, Pre/post-ToE MHW event rate per series. **c**, MHW duration distribution pre vs post-ToE (violins, log y-axis). **d**, GEV return-level curves per (series × season).

**Figure 4 | Event attribution via GAM de-forcing for severe cumulative-intensity events.** **a**, SD22 bottom annual cumulative MHW intensity (E2; grey bars), GAM-fitted secular trend (red), and de-forced counterfactual E2 (green dashed). **b**, Probability ratio as a function of E2 threshold (60–200 °C-days) for each series with 95% bootstrap CI ribbons. **c**, Same for FAR. **d**, Headline lollipop: PR per series at E2 = 150 °C-days with FAR annotation.

**Figure 5 | Record-shattering extremes under non-stationary GEV.** **a**, Classification tile plot (series × season × year) under non-stationary classification: normal, elevated, record-breaking, or record-shattering. **b**, Non-stationary GEV location-parameter slope μ₁ per (series × season); positive bars indicate accelerating extremes. **c**, SD22 bottom JJA annual maximum anomaly time series with the time-varying 1000-year return level under the non-stationary GEV (red dashed). **d**, Per-(series × season) count of record-shattering years.

---

[Word count main text (Sections 1–3) target: ≤3000. Recompute after final draft.]
