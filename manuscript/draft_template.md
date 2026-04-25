# Anthropogenic warming has driven marine heatwaves in the Western Baltic Sea beyond historical precedent

[Gui Surname]^1^, [coauthors TBD], Christian Möllmann^1\*^

^1^Institute of Marine Ecosystem and Fishery Science, Universität Hamburg, Hamburg, Germany.

\*e-mail: cmo7691@googlemail.com

---

Marine heatwaves devastate coastal ecosystems, yet attribution in semi-enclosed seas with complex hydrography remains scarce. Here we present an integrated detection-and-attribution framework for the Western Baltic Sea spanning 75 years of daily *in situ* temperature observations across two ICES subdivisions and two depths. The forced warming signal has permanently emerged above natural variability in {{num:toe.primary.n_emerged}} of {{num:toe.primary.n_total}} series–season combinations, with Time of Emergence between {{num:toe.primary.range_min}} and {{num:toe.primary.range_max}} and signal-to-noise ratios reaching {{num:snr.primary.range_max}}. State-space dynamic linear modelling identifies coherent multi-driver forcing from anthropogenic warming, the North Atlantic Oscillation and the Atlantic Multidecadal Oscillation. Probabilistic attribution shows that exceedance of the historical 90th-percentile threshold is now {{num:probabilistic.pr.range_min}}–{{num:probabilistic.pr.range_max}} times more likely than in the 1950–1970 reference period, and post-emergence marine heatwave events have lengthened by up to {{num:mhw.sd22_bottom.duration_change_pct}}%. For severe cumulative-intensity events in SD22 bottom water, the probability ratio reaches {{num:event_attribution.headline.pr}} (FAR = {{num:event_attribution.headline.far}}) relative to a counterfactual without the secular warming trend. The Western Baltic has crossed a climate threshold where marine heatwaves of historically unprecedented magnitude have become the new normal.

---

Marine heatwaves (MHWs) are discrete, prolonged anomalously warm-water events that cause mass mortality, drive habitat loss, trigger regime shifts in benthic communities, and disrupt commercial fisheries^1^. Globally, MHW frequency, duration, and cumulative intensity have risen sharply over the satellite era^2,3^, and recent extreme events in the North Pacific, Tasman Sea, and Mediterranean have catalysed both ecological devastation and rapid methodological development in the attribution literature.

The Western Baltic — comprising ICES Subdivisions 22 (Belt Sea) and 24 (Arkona Basin) — is among the fastest-warming marine regions on Earth^4^. Its shallow bathymetry, restricted exchange with the North Sea, and pronounced winter–summer stratification make it both ecologically vulnerable and analytically tractable: long, depth-resolved daily temperature records are available, and thermal forcing covaries with well-characterised external climate drivers (global mean surface temperature, GMST; North Atlantic Oscillation, NAO; Atlantic Multidecadal Oscillation, AMO). Western Baltic stocks of cod, herring and flatfish are at historically low abundance and are particularly sensitive to bottom-water warming and prolonged thermal stress during early life stages^5^. Yet most marine MHW attribution work has focused on open-ocean SST gridded products^6^, leaving semi-enclosed seas with mixed continental–oceanic forcing underrepresented in formal detection-and-attribution (D&A) frameworks.

Here we present a five-layer attribution cascade applied to four temperature time series (SD22 surface and bottom, SD24 surface and bottom) at daily resolution from 1950 to 2024. The cascade asks: (i) when did the forced signal emerge from natural variability; (ii) which external drivers explain it; (iii) how has MHW probability, frequency, duration and intensity changed; (iv) for specific severe events, what fraction is anthropogenically forced; (v) how unprecedented are recent extremes under non-stationary extreme-value models. Each layer uses methods established in the literature; their integration in a fully reproducible canonical pipeline is itself a methodological contribution.

**Time of Emergence.** Time-of-emergence analysis following Hawkins and Sutton^7^ (LOWESS smoother, *f* = 0.15; 2σ baseline-noise threshold; 5-year persistence; 1950–1985 primary baseline) detects permanent emergence of the forced warming signal in {{num:toe.primary.n_emerged}} of {{num:toe.primary.n_total}} series–season combinations, with central ToE estimates spanning {{num:toe.primary.range_min}}–{{num:toe.primary.range_max}} (Fig. 1a; Table 1). The earliest emergence occurs in SD22 bottom JJA at {{num:toe.primary.sd22_bottom.jja.year}} (90% CI [{{num:toe.primary.sd22_bottom.jja.ci_lower}}, {{num:toe.primary.sd22_bottom.jja.ci_upper}}]) and in SD22 surface MAM at {{num:toe.primary.sd22_surface.mam.year}} ([{{num:toe.primary.sd22_surface.mam.ci_lower}}, {{num:toe.primary.sd22_surface.mam.ci_upper}}]); the latest is SD24 bottom SON at {{num:toe.primary.sd24_bottom.son.year}} ([{{num:toe.primary.sd24_bottom.son.ci_lower}}, {{num:toe.primary.sd24_bottom.son.ci_upper}}]). Two combinations remain non-emerged under the 2σ persistence rule (SD22 surface JJA, SD22 bottom MAM), both just below threshold (SNR = {{num:toe.primary.sd22_surface.jja.snr}} and {{num:toe.primary.sd22_bottom.mam.snr}}). Recent-window (2015–2024) signal-to-noise ratios range from {{num:snr.primary.range_min}} to {{num:snr.primary.range_max}}, with the strongest emergence in SD22 bottom SON (SNR = {{num:toe.primary.sd22_bottom.son.snr}}). Sensitivity across three baselines confirms timing is robust to baseline choice (Fig. 1d). PELT and Bai-Perron changepoint detection on seasonal means converge on consensus changepoints clustered around 1985–1989, supporting the choice of the 1950–1985 primary baseline as ending before the 1988 Great Baltic Regime Shift^8^.

![**Fig. 1 | Time of Emergence across the Western Baltic Sea (1950–2024).** **a**, ToE-year heatmap (series × season). **b**, LOWESS signal extraction with 2σ emergence envelope, SD22 bottom JJA. **c**, SNR per series-season; horizontal dashed line at SNR = 2. **d**, Sensitivity of ToE year to baseline choice across three baselines.](../outputs/figures/main/fig_01_toe.png)

**Detection and attribution of external drivers.** We decompose the forced signal using a state-space dynamic linear model (DLM, KFAS implementation^9^) with a random-walk latent level plus regression coefficient γ on each external driver, fitted separately per (series × season × driver) with optimal lag. The DLM separates confounded slow trends — absorbed into the latent level — from driver-specific concurrent variability, providing a more conservative attribution than direct regression. Total Least Squares regression and proxy optimal fingerprinting are reported as Extended Data sensitivities. NAO scaling factors (γ > 0; 90% CI excludes zero) are detected in multiple seasons across all four series, with γ ranging {{num:fp.dlm_seasonal.nao.range_min}}–{{num:fp.dlm_seasonal.nao.range_max}} ({{num:fp.dlm_seasonal.nao.n_detected}} of {{num:fp.dlm_seasonal.nao.n_total}} combinations detected). AMO γ ranges {{num:fp.dlm_seasonal.amo.range_min}}–{{num:fp.dlm_seasonal.amo.range_max}} ({{num:fp.dlm_seasonal.amo.n_detected}}/{{num:fp.dlm_seasonal.amo.n_total}}). GMST is largely absorbed into the random-walk level — by construction in the DLM — and γ ranges {{num:fp.dlm_seasonal.gmst.range_min}}–{{num:fp.dlm_seasonal.gmst.range_max}} ({{num:fp.dlm_seasonal.gmst.n_detected}}/{{num:fp.dlm_seasonal.gmst.n_total}} detected), consistent with GMST acting as the dominant background trend rather than a year-to-year modulator.

A counterfactual reconstruction removes the GMST and AMO contributions from each daily series using median seasonal-DLM γ values (Fig. 2c,d). The reconstruction shows clearly elevated MHW frequency in the observed relative to the counterfactual climate from the late 1990s onward, with attributable MHW days reaching {{num:counterfactual.attributable_mhw_days_post2010.range_min}}–{{num:counterfactual.attributable_mhw_days_post2010.range_max}} cumulative days per series in the post-2010 period.

![**Fig. 2 | Detection–attribution via state-space DLM and counterfactual reconstruction.** **a**, Median DLM γ per (series × driver) with min–max range across seasons. **b**, Per-(series × season × driver) γ heatmap. **c**, Annual attributable MHW days per series. **d**, Observed (red) versus counterfactual (grey) MHW days, mean across series.](../outputs/figures/main/fig_02_fingerprinting.png)

**Marine-heatwave risk shift.** Probabilistic attribution following Stott *et al.*^10^ (1950–1970 reference, 2010–2024 current period, 90th percentile of reference) yields probability ratios of {{num:probabilistic.pr.range_min}}–{{num:probabilistic.pr.range_max}} and Fraction of Attributable Risk values of {{num:probabilistic.far.range_min}}–{{num:probabilistic.far.range_max}} across the four series (Fig. 3a). Kolmogorov–Smirnov tests reject distributional equivalence at *P* < 10^−70^ for every series. Comparing MHW events detected via the Hobday *et al.*^11^ hierarchical definition before and after each series-specific median ToE year, the post-emergence rate of MHW events per year is consistently elevated (risk ratios {{num:mhw.sd22_surface.risk_ratio}}–{{num:mhw.sd24_surface.risk_ratio}} across series; Fig. 3b). Mean MHW duration has increased by {{num:mhw.sd22_surface.duration_change_pct}}–{{num:mhw.sd22_bottom.duration_change_pct}}% across series, with bottom waters showing the largest relative changes (Fig. 3c). Generalised extreme value (GEV) analysis on annual maximum seasonal anomalies confirms that the upper tail of the temperature distribution has lengthened (Fig. 3d).

![**Fig. 3 | Probabilistic and event-rate attribution of marine-heatwave risk shift.** **a**, Probability ratio per series with 90% bootstrap CI; PR = 1 reference dashed. **b**, Pre/post-ToE MHW event rate per series. **c**, MHW duration distribution pre versus post-ToE (violins, log y-axis). **d**, GEV return-level curves per (series × season).](../outputs/figures/main/fig_03_mhw_risk.png)

**Event-scale attribution.** We applied the conditional event attribution framework of Shepherd^12^ and Philip *et al.*^13^ to annual cumulative MHW intensity (E2, °C-days). A generalised additive model with smooth s(year, *k* = 8) and REML fits the secular trend in E2; de-forced residuals plus the 1982–2000 mean form the counterfactual time series. For SD22 bottom water — the headline series of ecological concern because deep-water MHWs interact with the Baltic's bottom-oxygen problem — the probability ratio for E2 ≥ 150 °C-days in the 2014–2024 factual period is PR = {{num:event_attribution.headline.pr}} (95% bootstrap CI [{{num:event_attribution.sd22_bottom.e2_150.pr_ci_lower}}, {{num:event_attribution.sd22_bottom.e2_150.pr_ci_upper}}]), with FAR = {{num:event_attribution.headline.far}} ([{{num:event_attribution.sd22_bottom.e2_150.far_ci_lower}}, {{num:event_attribution.sd22_bottom.e2_150.far_ci_upper}}]; Fig. 4d). Threshold-sensitivity analysis across E2 = 60–200 °C-days confirms that the attribution signal is robust to the choice of intensity threshold (Fig. 4b,c).

![**Fig. 4 | Event attribution via GAM de-forcing for severe cumulative-intensity events.** **a**, SD22 bottom annual cumulative MHW intensity (grey bars), GAM-fitted secular trend (red), de-forced counterfactual (green dashed). **b**, Probability ratio as a function of E2 threshold per series with 95% bootstrap CI ribbons. **c**, Same for FAR. **d**, Headline lollipop: PR per series at E2 = 150 °C-days with FAR annotation.](../outputs/figures/main/fig_04_event_attribution.png)

**Record-shattering extremes.** We classify each season-year against return levels derived from a non-stationary GEV with linearly time-varying location parameter μ(*t*) = μ₀ + μ₁·*t*, following Fischer *et al.*^14^. Under this non-stationary classification, recent annual maxima are evaluated against an elevated reference, providing a methodologically conservative estimate of "record-shattering" events (those exceeding the 1000-year return level under the time-varying GEV). Across all four series and four seasons, {{num:eva.record_shattering.total}} record-shattering event(s) are identified under non-stationary classification (Fig. 5a). The non-stationary GEV provides significantly improved fit over the stationary baseline for several series–season combinations (positive μ₁ slope; Fig. 5b), confirming that the extreme-value distribution itself is shifting, not merely the central tendency. Under the alternative stationary classification (Extended Data) the record-shattering count is substantially higher, but is methodologically inconsistent with the rest of the cascade, which rejects stationarity at multiple levels.

![**Fig. 5 | Record-shattering extremes under non-stationary GEV.** **a**, Classification tile plot (series × season × year): normal, elevated, record-breaking, record-shattering. **b**, Non-stationary GEV location-parameter slope μ₁ per (series × season). **c**, SD22 bottom JJA annual maximum anomaly with time-varying 1000-year return level (red dashed). **d**, Per-(series × season) record-shattering count.](../outputs/figures/main/fig_05_record_shattering.png)

The convergence of the five attribution layers presents an internally consistent picture: the forced warming signal has permanently emerged in nearly all series–season combinations ({{num:toe.primary.n_emerged}}/{{num:toe.primary.n_total}}), is detectable in fingerprints of NAO and AMO (and absorbed into the secular trend by GMST), has shifted the temperature distribution by a factor of {{num:probabilistic.pr.range_min}}–{{num:probabilistic.pr.range_max}}× at the 90th percentile, has nearly doubled or tripled MHW duration in bottom waters, and has produced cumulative-intensity events whose anthropogenic attribution is robust to threshold choice. The bottom-water early-emergence pattern (SD22 bottom JJA emerging at {{num:toe.primary.sd22_bottom.jja.year}}; SNR up to {{num:toe.primary.sd22_bottom.son.snr}} in SON) is particularly striking: the deepest refugial habitats — historically buffered by stratification and slow heat penetration — have lost their climate buffer earliest.

The choice between stationary and non-stationary classification of "record-shattering" events is not a methodological detail; it is a substantive scientific position. A stationary classification asks: *under the climate of the past, how unusual is today?* A non-stationary classification asks: *given that the climate is changing, are today's extremes outpacing the trend itself?* We adopt the latter because the rest of the cascade rejects stationarity. Our {{num:eva.record_shattering.total}} non-stationary record-shattering event(s) are therefore a strict, time-aware count.

The post-emergence near-tripling of MHW duration in bottom waters (up to +{{num:mhw.sd22_bottom.duration_change_pct}}% in SD22 bottom) is ecologically consequential. Western Baltic cod populations are at historically low abundance, and bottom-water MHWs interact compoundingly with chronic deoxygenation: warmer water holds less oxygen, and metabolic demand increases with temperature. Spring (MAM) temperature anomalies coincide with critical larval development windows for multiple commercial species. The depth-dependence of warming — bottom emerging earlier than surface in SD22 — suggests that monitoring programmes focused on sea-surface temperature systematically underestimate the timing and severity of climate impacts in the deep, ecologically critical layers.

Limitations include that the four temperature series are spatial averages over ICES subdivisions; finer-scale heterogeneity requires high-resolution modelling. Our framework provides empirical attribution to observed external drivers, not to specific emission pathways; the latter would require coupled-model ensembles. Compound extremes (MHW × deoxygenation × salinity anomalies) deserve integrated multi-stressor analysis, and extension to biological response variables (recruitment, growth, distribution shifts) would close the climate-to-ecosystem-impact chain.

---

**Table 1 | Time of Emergence per series and season under the 1950–1985 primary baseline.** Year of emergence with 90% block-bootstrap confidence interval and signal-to-noise ratio (2015–2024 mean signal anomaly relative to baseline σ). 'n.e.' = not emerged under the 2σ persistence rule.

{{table:toe_results_primary.csv|cols=series_id,season,toe_year,ci_lower,ci_upper,snr|digits=2}}

---

## Online content

Any methods, additional references, Nature Research reporting summaries, source data, extended data, supplementary information, acknowledgements, peer review information, details of author contributions and competing interests, and statements of data and code availability are available at [DOI to be added].

---

## Methods

### Data

Daily mean water temperatures for ICES Subdivisions 22 and 24, surface and bottom layers, 1950-01-01 to 2024-12-31 (n = 27,394 daily values per series). Quality-controlled to a physical range of −2 to 30 °C; canonical input layer with provenance documented in `outputs/tables/data_provenance.csv` and quality-control results in `outputs/reports/data_qc_report.md`. External climate-driver indices: GMST anomaly (HadCRUT5-equivalent), NAO and AMO (monthly).

### Time of Emergence

For each (series × season × baseline) combination, seasonal means require ≥ 60% calendar-day completeness; the LOWESS-smoothed signal (*f* = 0.15) is compared against 2σ of the LOWESS-residual variability during the baseline window, requiring ≥ 5 consecutive years of exceedance for emergence^7^. Bootstrap 90% confidence intervals come from a 5-year block bootstrap of residuals (*n* = 1,000). Three baselines tested: 1950–1985 (primary, informed by changepoint analysis), 1950–1980 (conservative), 1961–1990 (WMO standard).

### Changepoint analysis

PELT changepoint detection (`changepoint::cpt.meanvar`, MBIC penalty, minimum segment length 5 years) and Bai–Perron structural-break detection (`strucchange::breakpoints`) are applied to seasonal means. Consensus changepoints are years detected by both methods within ±2 years.

### Detection and attribution

We use a state-space dynamic linear model (`KFAS`^9^): *y*~*t*~ = α~*t*~ + γ *x*~*t*~ + ε~*t*~ with α~*t*~ = α~*t−*1~ + η~*t*~ (random-walk latent level, Q for the regression coefficient set to zero so γ is constant in time). Maximum-likelihood parameter estimation via the Kalman filter and smoother. For seasonal analysis, the regression is fitted separately for each (series × season × driver) over a lag grid (NAO 0–2 years, AMO 0–5 years), with the lag minimising RMSE selected. Per-(series × driver) headline γ is the median of the four seasonal γ values. Total Least Squares (errors-in-variables via SVD) and proxy optimal fingerprinting (smoothing-spline forced signal, circular block bootstrap CI) are reported as Extended Data sensitivities.

### Counterfactual reconstruction

Daily counterfactual temperature: *T*~cf~(*t*) = *T*~obs~(*t*) − Σ~*d*~ γ~*d*~ · (driver~*d*~(*t*) − μ~*d*~), where *d* ∈ {GMST, AMO}, γ~*d*~ is the per-series median seasonal DLM coefficient, monthly drivers are linearly interpolated to daily resolution, and μ~*d*~ is the mean of driver *d* over the 1950–1985 baseline. MHWs detected on both observed and counterfactual series via simplified Hobday *et al.* (2016) thresholds; the difference in MHW days per year defines attributable MHW burden.

### Probabilistic attribution

PR = *P*~1~ / *P*~0~ for exceedance of the 90th percentile of the 1950–1970 daily-temperature distribution; *P*~0~ = baseline exceedance probability, *P*~1~ = current (2010–2024) exceedance probability. FAR = 1 − 1/PR. Bootstrap (*n* = 10,000) confidence intervals from independent resampling of reference and current daily values. Kolmogorov–Smirnov tests assess full-distribution shift.

### Marine-heatwave detection and pre/post-ToE attribution

MHWs detected with the Hobday *et al.*^11^ hierarchical definition via the `heatwaveR` R package: ≥ 5 consecutive days exceeding the day-of-year 90th percentile (11-day window) of the 1950–1980 climatology. Pre/post-ToE comparison uses the median ToE year per series; risk ratios = (events~post~ / years~post~) / (events~pre~ / years~pre~).

### Event attribution

Annual cumulative MHW intensity *E*~2~ (°C-days) per series; secular trend via GAM with smooth *s*(year, *k* = 8), REML method (`mgcv`); de-forced *E*~2~ = 1982–2000 mean + GAM residuals. PR and FAR for *E*~2~ exceedance at threshold values 60–200 °C-days (step 10), bootstrap *n* = 5,000, with Haldane–Anscombe continuity correction. Headline result: SD22 bottom at *E*~2~ = 150 °C-days.

### Extreme value analysis and record-shattering classification

Annual maximum seasonal anomaly per (series × season) fitted to GEV via maximum likelihood (`extRemes::fevd`); return levels for periods 10, 50, 100, 500, 1,000 years. Non-stationary GEV with `location.fun ~ year` compared to stationary via likelihood-ratio test. Classification: *normal* (annual max < 10-year return level), *record-breaking* (exceeds prior cumulative max), *record-shattering* (exceeds 1,000-year return level under the non-stationary GEV).

### Reproducibility

The complete pipeline lives at <https://github.com/USERNAME/ncc_pipeline> (DOI to be minted at submission via Zenodo). Run: `R -e "renv::restore(); targets::tar_make()"`. R version 4.5.3, package versions in `renv.lock`, random seed 20260424. All numbers in this manuscript are auto-injected from `outputs/numbers.json` via `R/inject_numbers.R`.

---

## Data availability

Daily Western Baltic temperature observations and harmonised driver indices (GMST, NAO, AMO) are deposited at [PANGAEA / institutional repository — TBD] with DOI [TBD]. The canonical data layer is also available in the public GitHub repository (see Code availability).

## Code availability

Full analysis pipeline at <https://github.com/USERNAME/ncc_pipeline> (Zenodo DOI to be minted at submission). Single command — `R -e "renv::restore(); targets::tar_make()"` — reproduces every number, table, and figure in this Article.

## Acknowledgements

[Funding sources, data providers, reviewers — TBD]

## Author contributions

C.M. and [Lead] conceptualised the study. [Lead] performed the formal analysis, wrote the software, curated the data, produced the visualisations, and wrote the original draft. C.M. supervised the project. All authors reviewed and edited the manuscript and approved the final version.

## Competing interests

The authors declare no competing interests.

---

## References

1. Smale, D. A. *et al.* Marine heatwaves threaten global biodiversity and the provision of ecosystem services. *Nat. Clim. Change* **9**, 306–312 (2019).
2. Oliver, E. C. J. *et al.* Longer and more frequent marine heatwaves over the past century. *Nat. Commun.* **9**, 1324 (2018).
3. Oliver, E. C. J. *et al.* Marine heatwaves. *Annu. Rev. Mar. Sci.* **13**, 313–342 (2021).
4. Belkin, I. M. Rapid warming of large marine ecosystems. *Prog. Oceanogr.* **81**, 207–213 (2009).
5. Voss, R. *et al.* Ecological–economic sustainability of the Baltic cod fisheries under ocean warming and acidification. *J. Environ. Manage.* **238**, 110–120 (2019).
6. Laufkötter, C., Zscheischler, J. & Frölicher, T. L. High-impact marine heatwaves attributable to human-induced global warming. *Science* **369**, 1621–1625 (2020).
7. Hawkins, E. & Sutton, R. Time of emergence of climate signals. *Geophys. Res. Lett.* **39**, L01702 (2012).
8. Möllmann, C., Diekmann, R., Müller-Karulis, B., Kornilovs, G., Plikshs, M. & Axe, P. Reorganization of a large marine ecosystem due to atmospheric and anthropogenic pressure: a discontinuous regime shift in the Central Baltic Sea. *Glob. Change Biol.* **15**, 1377–1393 (2009).
9. Helske, J. KFAS: Exponential family state space models in R. *J. Stat. Softw.* **78**, 1–39 (2017).
10. Stott, P. A., Stone, D. A. & Allen, M. R. Human contribution to the European heatwave of 2003. *Nature* **432**, 610–614 (2004).
11. Hobday, A. J. *et al.* A hierarchical approach to defining marine heatwaves. *Prog. Oceanogr.* **141**, 227–238 (2016).
12. Shepherd, T. G. *et al.* Storylines: an alternative approach to representing uncertainty in physical aspects of climate change. *Clim. Change* **151**, 555–571 (2018).
13. Philip, S. Y. *et al.* A protocol for probabilistic extreme event attribution analyses. *Adv. Stat. Climatol. Meteorol. Oceanogr.* **6**, 177–203 (2020).
14. Fischer, E. M., Sippel, S. & Knutti, R. Increasing probability of record-shattering climate extremes. *Nat. Clim. Change* **11**, 689–695 (2021).

---

## Extended Data

### Extended Data Table 1 | Seasonal DLM γ summary per (series × driver)

Median γ across the four seasons with min–max range and number of seasons in which γ is detected (90% CI excludes zero).

{{table:fingerprinting_dlm_seasonal_summary.csv|cols=series_id,driver,gamma_median_seasons,gamma_min_seasons,gamma_max_seasons,n_detected_seasons|digits=3}}

### Extended Data Table 2 | MHW pre/post-ToE attribution per series

Median ToE year, event counts pre/post, risk ratio, FAR, and mean-duration change (%).

{{table:mhw_pre_post_toe.csv|cols=series_id,toe_year,n_events_pre,n_events_post,risk_ratio,far,mean_duration_pre,mean_duration_post,duration_change_pct|digits=2}}

### Extended Data Table 3 | Event attribution at *E*~2~ = 150 °C-days per series

Factual exceedance count, counterfactual count, PR, FAR (with 95% bootstrap CIs).

{{table:event_attribution_main.csv|cols=series_id,n,x_factual,x_counterfactual,pr,pr_ci_lower,pr_ci_upper,far,far_ci_lower,far_ci_upper|digits=2}}

### Extended Data Table 4 | Non-stationary GEV fit per (series × season)

Location-parameter slope μ₁, likelihood-ratio *P*-value vs stationary, AIC for both models.

{{table:eva_nonstationary.csv|cols=series_id,season,mu_slope,p_lrt,aic_stationary,aic_ns|digits=3}}
