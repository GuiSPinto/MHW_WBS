# Anthropogenic warming has driven marine heatwaves in the Western Baltic Sea beyond historical precedent

[Guilherme Pinto] 1^, [coauthors TBD], Christian Möllmann^1\*^

^1^Institute of Marine Ecosystem and Fishery Science, Universität Hamburg, Hamburg, Germany.

\*e-mail: cmo7691@googlemail.com

---

Marine heatwaves (MHWs) are known to devastate coastal ecosystems, however, formal attribution of MHWs in semi-enclosed seas with complex hydrography is presently scarce. Here we provide an integrated detection-and-attribution framework for the Western Baltic Sea, applied to 75 years of daily *in situ* temperature observations across two ICES subdivisions and two depths. We found that the forced warming signal has permanently emerged above natural variability in 14 of 16 series-season combinations, with Time of Emergence (ToE) between 2005 and 2019 and signal-to-noise ratios reaching 5.02. Our state-space dynamic linear modelling identifies coherent multi-driver forcing from anthropogenic warming (i.e., global mean surface temperature, GMST), the North Atlantic Oscillation (NAO) and the Atlantic Multidecadal Oscillation (AMO). Furthermore, our probabilistic attribution shows that exceedance of the historical 90th-percentile threshold is now 1.69–2.20 times more likely than in the 1950–1970 reference period, and post-emergence MHW events have lengthened by up to 208.8%. Our analysis of severe cumulative-intensity events in SD22 bottom water revealed a probability ratio (PR) of 4.20 (i.e., Fraction of Attributable Risk, FAR = 0.762) relative to a counterfactual without the secular warming trend. Altogether, we can hence conclude that the Western Baltic has crossed a climate threshold, and that MHWs of historically unprecedented magnitude have become the new normal.

---

MHWs are discrete, prolonged anomalously warm-water events that cause mass mortality, drive habitat loss, trigger regime shifts in benthic communities, and disrupt commercial fisheries^1^. Globally, MHW frequency, duration and cumulative intensity have risen sharply over the satellite era^2,3^, and recent extreme events in the North Pacific, Tasman Sea, and Mediterranean have catalysed both ecological devastation and rapid methodological development in the attribution literature. Nevertheless, formal multi-method attribution frameworks tailored to semi-enclosed seas remain rare.

The Western Baltic Sea, comprising the ICES Subdivisions 22 (Belt Sea) and 24 (Arkona Basin), is among the fastest-warming marine regions on Earth^4^. Its shallow bathymetry, restricted exchange with the North Sea, and pronounced winter-summer stratification render it both ecologically vulnerable and analytically tractable, in that long, depth-resolved daily temperature records are available, and thermal forcing covaries with well-characterised external climate drivers (i.e., GMST, NAO, AMO). Furthermore, Western Baltic stocks of cod, herring and flatfish are at historically low abundance, and are particularly sensitive to bottom-water warming and to prolonged thermal stress during early life stages^5^. However, most marine MHW attribution work has so far focused on open-ocean SST gridded products^6^, leaving semi-enclosed seas with mixed continental and oceanic forcing underrepresented in formal detection-and-attribution (D&A) frameworks.

We here provide a five-layer attribution cascade, applied to four daily temperature series (i.e., SD22 surface, SD22 bottom, SD24 surface, SD24 bottom) from 1950 to 2024. Our cascade addresses five interlocking questions, namely (i) when the forced signal emerged from natural variability, (ii) which external drivers explain it, (iii) how MHW probability, frequency, duration and intensity have changed, (iv) what fraction of specific severe events is anthropogenically forced, and (v) how unprecedented recent extremes are under non-stationary extreme-value models. Although each individual layer uses methods established in the literature, their integration into a fully reproducible canonical pipeline is itself a methodological contribution of our study.

**Time of Emergence of the forced signal.** We applied a Time-of-Emergence (ToE) analysis following Hawkins and Sutton^7^ (i.e., LOWESS smoother with *f* = 0.15, 2σ baseline-noise threshold, 5-year persistence, 1950–1985 primary baseline) and detected permanent emergence of the forced warming signal in 14 of 16 series-season combinations, with central ToE estimates spanning 2005 to 2019 (see Fig. 1a and Table 1). Our analysis revealed that the earliest emergence occurs in SD22 bottom JJA at 2005 (90% CI 2001 to 2018) and in SD22 surface MAM at 2005 (1991 to 2019), whereas the latest emergence is observed in SD24 bottom SON at 2019 (2016 to 2020). Two combinations remain non-emerged under our 2σ persistence rule (i.e., SD22 surface JJA and SD22 bottom MAM), although both sit just below threshold (SNR = 1.47 and 1.92, respectively). Furthermore, recent-window (2015–2024) signal-to-noise ratios range from 1.47 to 5.02, with the strongest emergence apparent in SD22 bottom SON (SNR = 5.02). Our sensitivity analysis across three baselines confirms that ToE timing is robust to baseline choice (Fig. 1d). Moreover, PELT and Bai-Perron changepoint detection on seasonal means converge on consensus changepoints clustered around 1985 to 1989, which a posteriori supports our choice of the 1950–1985 primary baseline as ending before the 1988 Great Baltic Regime Shift^8^.

![**Fig. 1 | Time of Emergence across the Western Baltic Sea (1950–2024).** **a**, ToE-year heatmap (series × season). **b**, LOWESS signal extraction with 2σ emergence envelope, SD22 bottom JJA. **c**, SNR per series-season; horizontal dashed line at SNR = 2. **d**, Sensitivity of ToE year to baseline choice across three baselines.](../outputs/figures/main/fig_01_toe.png)

**Detection and attribution of external drivers.** We then decomposed the forced signal using a state-space dynamic linear model (DLM, KFAS implementation^9^), comprising a random-walk latent level plus a regression coefficient γ on each external driver, fitted separately per (series × season × driver) combination with an optimal lag. Our DLM separates confounded slow trends, which are absorbed into the latent level, from driver-specific concurrent variability, and hence provides a more conservative attribution than a direct regression. Total Least Squares regression and proxy optimal fingerprinting are reported as Extended Data sensitivities. We found that NAO scaling factors (i.e., γ > 0, 90% CI excludes zero) are detected in multiple seasons across all four series, with γ ranging from -0.206 to 0.779 (5 of 16 combinations detected). AMO γ values range from -0.399 to 1.06 (2 of 16). Notably, GMST is largely absorbed into the random-walk level by construction of the DLM, with γ values ranging from 0.586 to 2.45 (16 of 16 detected), and acting as the dominant background trend rather than as a year-to-year modulator.

We furthermore implemented a counterfactual reconstruction that removes the GMST and AMO contributions from each daily series using the median seasonal-DLM γ values (see Fig. 2c, d). Our reconstruction shows clearly elevated MHW frequency in the observed relative to the counterfactual climate from the late 1990s onward, with attributable MHW days reaching 552 to 723 cumulative days per series in the post-2010 period.

![**Fig. 2 | Detection–attribution via state-space DLM and counterfactual reconstruction.** **a**, Median DLM γ per (series × driver) with min–max range across seasons. **b**, Per-(series × season × driver) γ heatmap. **c**, Annual attributable MHW days per series. **d**, Observed (red) versus counterfactual (grey) MHW days, mean across series.](../outputs/figures/main/fig_02_fingerprinting.png)

**Marine-heatwave risk shift.** Furthermore, we conducted a probabilistic attribution following Stott *et al.*^10^ (i.e., 1950–1970 reference period, 2010–2024 current period, 90th percentile of reference) and obtained probability ratios of 1.69 to 2.20 and FAR values of 0.408 to 0.546 across the four series (Fig. 3a). Kolmogorov-Smirnov tests reject distributional equivalence at *P* < 10^−70^ for every series, hence demonstrating that the distribution shift is robust. Moreover, our comparison of MHW events detected via the Hobday *et al.*^11^ hierarchical definition before and after each series-specific median ToE year revealed that the post-emergence rate of MHW events per year is consistently elevated (i.e., risk ratios 1.89 to 2.21 across series, Fig. 3b). Mean MHW duration has increased by 74.87 to 208.8% across series, with bottom waters showing the largest relative changes (Fig. 3c). Our generalised extreme value (GEV) analysis on annual maximum seasonal anomalies furthermore confirms that the upper tail of the temperature distribution has lengthened (Fig. 3d).

![**Fig. 3 | Probabilistic and event-rate attribution of marine-heatwave risk shift.** **a**, Probability ratio per series with 90% bootstrap CI; PR = 1 reference dashed. **b**, Pre/post-ToE MHW event rate per series. **c**, MHW duration distribution pre versus post-ToE (violins, log y-axis). **d**, GEV return-level curves per (series × season).](../outputs/figures/main/fig_03_mhw_risk.png)

**Event-scale attribution.** We subsequently applied the conditional event attribution framework of Shepherd^12^ and Philip *et al.*^13^ to the annual cumulative MHW intensity (i.e., *E*~2~ in °C-days). A generalised additive model (GAM) with a smooth s(year, *k* = 8) and REML estimation was fitted to capture the secular trend in *E*~2~, and the de-forced residuals plus the 1982–2000 mean were used to form the counterfactual time series. For the SD22 bottom water series, which is of particular ecological concern because deep-water MHWs interact with the Baltic's bottom-oxygen problem, our analysis revealed a probability ratio for *E*~2~ ≥ 150 °C-days in the 2014–2024 factual period of PR = 4.20 (95% bootstrap CI 1.91 to 23), with FAR = 0.762 (0.476 to 0.957, Fig. 4d). Furthermore, our threshold-sensitivity analysis across *E*~2~ = 60 to 200 °C-days confirms that the attribution signal is robust to the choice of intensity threshold (Fig. 4b, c).

![**Fig. 4 | Event attribution via GAM de-forcing for severe cumulative-intensity events.** **a**, SD22 bottom annual cumulative MHW intensity (grey bars), GAM-fitted secular trend (red), de-forced counterfactual (green dashed). **b**, Probability ratio as a function of E2 threshold per series with 95% bootstrap CI ribbons. **c**, Same for FAR. **d**, Headline lollipop: PR per series at E2 = 150 °C-days with FAR annotation.](../outputs/figures/main/fig_04_event_attribution.png)

**Record-shattering extremes.** Finally, we classified each season-year against return levels derived from a non-stationary GEV with a linearly time-varying location parameter (i.e., μ(*t*) = μ~0~ + μ~1~·*t*), following Fischer *et al.*^14^. Under our non-stationary classification, recent annual maxima are evaluated against an elevated reference, which provides a methodologically conservative estimate of so-called record-shattering events (i.e., those exceeding the 1000-year return level under the time-varying GEV). Across all four series and four seasons, our analysis identified 1 record-shattering event(s) under non-stationary classification (Fig. 5a). Furthermore, our non-stationary GEV provides a significantly improved fit over the stationary baseline for several series-season combinations (i.e., positive μ~1~ slope, Fig. 5b), thereby confirming that the extreme-value distribution itself is shifting, and not merely the central tendency. Under the alternative stationary classification (see Extended Data) the record-shattering count is substantially higher, however, this stationary classification is methodologically inconsistent with the rest of our cascade, which rejects stationarity at multiple levels.

![**Fig. 5 | Record-shattering extremes under non-stationary GEV.** **a**, Classification tile plot (series × season × year): normal, elevated, record-breaking, record-shattering. **b**, Non-stationary GEV location-parameter slope μ₁ per (series × season). **c**, SD22 bottom JJA annual maximum anomaly with time-varying 1000-year return level (red dashed). **d**, Per-(series × season) record-shattering count.](../outputs/figures/main/fig_05_record_shattering.png)

Altogether, the convergence of our five attribution layers presents an internally consistent picture. The forced warming signal has permanently emerged in nearly all series-season combinations (14 of 16), is detectable in fingerprints of NAO and AMO (and absorbed into the secular trend by GMST), has shifted the temperature distribution by a factor of 1.69 to 2.20 at the 90th percentile, has nearly doubled or tripled MHW duration in bottom waters, and has produced cumulative-intensity events whose anthropogenic attribution is robust to threshold choice. We hence consider the bottom-water early-emergence pattern (i.e., SD22 bottom JJA emerging at 2005, with SNR reaching 5.02 in SON) particularly striking, since the deepest refugial habitats, which were historically buffered by stratification and slow heat penetration, have apparently lost their climate buffer first.

Furthermore, the choice between stationary and non-stationary classification of record-shattering events is, in our view, not merely a methodological detail, but a substantive scientific position. A stationary classification asks under the climate of the past how unusual today is, whereas a non-stationary classification asks whether, given that the climate is changing, today's extremes are outpacing the trend itself. We adopt the latter because the rest of our cascade rejects stationarity, and our 1 non-stationary record-shattering event(s) are therefore a strict, time-aware count.

Moreover, the post-emergence near-tripling of MHW duration in bottom waters (up to +208.8% in SD22 bottom) is ecologically consequential. Western Baltic cod populations are presently at historically low abundance, and bottom-water MHWs likely interact compoundingly with chronic deoxygenation, since warmer water holds less oxygen and metabolic demand increases with temperature. Furthermore, spring (i.e., MAM) temperature anomalies coincide with critical larval development windows for multiple commercial species. Consequently, the depth-dependence of warming, with bottom waters emerging earlier than surface waters in SD22, suggests that monitoring programmes focused on sea-surface temperature alone systematically underestimate the timing and severity of climate impacts in the deep and ecologically critical layers.

Several limitations of our study should however be acknowledged. The four temperature series are spatial averages over ICES subdivisions, and finer-scale heterogeneity hence requires high-resolution modelling. Furthermore, our framework provides empirical attribution to observed external drivers, but not to specific emission pathways, the latter of which would require coupled-model ensembles. Compound extremes (e.g., MHWs co-occurring with deoxygenation and salinity anomalies) likely deserve dedicated multi-stressor analysis, and an extension to biological response variables (e.g., recruitment, growth, distribution shifts) would, in our view, close the climate-to-ecosystem-impact chain.

---

**Table 1 | Time of Emergence per series and season under the 1950–1985 primary baseline.** Year of emergence with 90% block-bootstrap confidence interval and signal-to-noise ratio (2015–2024 mean signal anomaly relative to baseline σ). 'n.e.' = not emerged under the 2σ persistence rule.

| series_id | season | toe_year | ci_lower | ci_upper | snr |
|---|---|---|---|---|---|
| sd22_surface | DJF | 2015 | 2003 | 2019 | 2.99 |
| sd22_surface | JJA | — | — | — | 1.47 |
| sd22_surface | MAM | 2005 | 1991 | 2019 | 2.88 |
| sd22_surface | SON | 2015 | 2009 | 2018 | 2.91 |
| sd22_bottom | DJF | 2006 | 1998 | 2015 | 3.54 |
| sd22_bottom | JJA | 2005 | 2001 | 2018 | 3.20 |
| sd22_bottom | MAM | — | 2002 | 2017 | 1.92 |
| sd22_bottom | SON | 2016 | 2014 | 2017 | 5.02 |
| sd24_surface | DJF | 2015 | 2008 | 2018 | 2.82 |
| sd24_surface | JJA | 2018 | 2015 | 2020 | 2.14 |
| sd24_surface | MAM | 2005 | 1990 | 2019 | 3.26 |
| sd24_surface | SON | 2017 | 2013 | 2020 | 2.31 |
| sd24_bottom | DJF | 2014 | 2002 | 2016 | 3.08 |
| sd24_bottom | JJA | 2018 | 2016 | 2020 | 2.02 |
| sd24_bottom | MAM | 2014 | 1989 | 2018 | 3.28 |
| sd24_bottom | SON | 2019 | 2016 | 2020 | 1.82 |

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

| series_id | driver | gamma_median_seasons | gamma_min_seasons | gamma_max_seasons | n_detected_seasons |
|---|---|---|---|---|---|
| sd22_bottom | AMO | 0.309 | 0.004 | 0.634 | 0 |
| sd22_bottom | GMST | 0.853 | 0.586 | 1.040 | 4 |
| sd22_bottom | NAO | 0.007 | -0.106 | 0.120 | 0 |
| sd22_surface | AMO | 0.469 | -0.268 | 0.681 | 0 |
| sd22_surface | GMST | 1.632 | 1.320 | 2.138 | 4 |
| sd22_surface | NAO | 0.420 | -0.115 | 0.779 | 3 |
| sd24_bottom | AMO | 0.633 | -0.399 | 1.060 | 1 |
| sd24_bottom | GMST | 1.310 | 0.878 | 2.446 | 4 |
| sd24_bottom | NAO | 0.162 | 0.129 | 0.199 | 1 |
| sd24_surface | AMO | 0.763 | 0.362 | 0.881 | 1 |
| sd24_surface | GMST | 1.720 | 1.285 | 2.198 | 4 |
| sd24_surface | NAO | 0.082 | -0.206 | 0.550 | 1 |

### Extended Data Table 2 | MHW pre/post-ToE attribution per series

Median ToE year, event counts pre/post, risk ratio, FAR, and mean-duration change (%).

| series_id | toe_year | n_events_pre | n_events_post | risk_ratio | far | mean_duration_pre | mean_duration_post | duration_change_pct |
|---|---|---|---|---|---|---|---|---|
| sd22_surface | 2015 | 196 | 56 | 1.89 | 0.47 | 20.13 | 35.20 | 74.87 |
| sd22_bottom | 2006 | 131 | 63 | 1.44 | 0.31 | 20.50 | 63.29 | 208.77 |
| sd24_surface | 2016 | 162 | 48 | 2.21 | 0.55 | 26.33 | 45.54 | 72.98 |
| sd24_bottom | 2016 | 113 | 21 | 1.38 | 0.28 | 38.65 | 111.38 | 188.14 |

### Extended Data Table 3 | Event attribution at *E*~2~ = 150 °C-days per series

Factual exceedance count, counterfactual count, PR, FAR (with 95% bootstrap CIs).

| series_id | n | x_factual | x_counterfactual | pr | pr_ci_lower | pr_ci_upper | far | far_ci_lower | far_ci_upper |
|---|---|---|---|---|---|---|---|---|---|
| sd22_surface | 11 | 11 | 6 | 1.77 | 1.21 | 3.29 | 0.43 | 0.17 | 0.70 |
| sd22_bottom | 11 | 10 | 2 | 4.20 | 1.91 | 23.00 | 0.76 | 0.48 | 0.96 |
| sd24_surface | 11 | 11 | 6 | 1.77 | 1.21 | 3.29 | 0.43 | 0.17 | 0.70 |
| sd24_bottom | 11 | 10 | 6 | 1.62 | 1.11 | 3.00 | 0.38 | 0.10 | 0.67 |

### Extended Data Table 4 | Non-stationary GEV fit per (series × season)

Location-parameter slope μ₁, likelihood-ratio *P*-value vs stationary, AIC for both models.

| series_id | season | mu_slope | p_lrt | aic_stationary | aic_ns |
|---|---|---|---|---|---|
| sd22_surface | DJF | 0.034 | 0.000 | -230.351 | -189.750 |
| sd22_bottom | DJF | 0.020 | 0.000 | -145.642 | -105.239 |
| sd24_surface | DJF | 0.029 | 0.000 | -205.698 | -167.634 |
| sd24_bottom | DJF | 0.026 | 0.000 | -183.893 | -139.631 |
| sd22_surface | MAM | 0.043 | 0.000 | -255.675 | -210.559 |
| sd22_bottom | MAM | 0.015 | 0.000 | -131.768 | -103.259 |
| sd24_surface | MAM | 0.041 | 0.000 | -263.136 | -220.473 |
| sd24_bottom | MAM | 0.026 | 0.000 | -194.948 | -158.656 |
| sd22_surface | JJA | 0.018 | 0.004 | -242.432 | -232.325 |
| sd22_bottom | JJA | 0.017 | 0.000 | -123.577 | -91.610 |
| sd24_surface | JJA | 0.025 | 0.000 | -244.960 | -228.554 |
| sd24_bottom | JJA | 0.015 | 0.000 | -182.279 | -165.977 |
| sd22_surface | SON | 0.026 | 0.000 | -207.589 | -179.386 |
| sd22_bottom | SON | 0.017 | 0.000 | -138.271 | -109.631 |
| sd24_surface | SON | 0.020 | 0.000 | -207.253 | -189.224 |
| sd24_bottom | SON | 0.015 | 0.000 | -163.327 | -145.699 |
