# Anthropogenic warming has driven marine heatwaves in the Western Baltic Sea beyond historical precedent

Guilherme Pinto<sup>1,*</sup>, Hans-Harald Hinrichsen<sup>2,§</sup>, Andreas Lehmann<sup>2</sup>, Rudi Voss<sup>1,3</sup>, Martin Quaas<sup>1</sup>, Christian Möllmann<sup>4,*</sup>

<sup>1</sup>German Centre for Integrative Biodiversity Research (iDiv), Halle-Jena-Leipzig, Leipzig, Germany
<sup>2</sup>GEOMAR Helmholtz Centre for Ocean Research Kiel, Kiel, Germany
<sup>3</sup>Center for Ocean and Society (CeOS), Christian-Albrechts-University Kiel, Kiel, Germany
<sup>4</sup>Institute of Marine Ecosystem and Fisheries Science (IMF), Earth and Society Research Hub (ESRAH), Hamburg University, Hamburg, Germany
<sup>§</sup>deceased

\*e-mail: guilherme.pinto@idiv.de

---

Marine heatwaves (MHWs) are known to devastate coastal ecosystems, however, formal attribution of MHWs in semi-enclosed seas with complex hydrography is presently scarce. Here we provide an integrated detection-and-attribution framework for the Western Baltic Sea, applied to 75 years of modelled daily temperature values across two subareas and two depths. We found that the forced warming signal has emerged above natural variability in 14 of 16 series-season combinations (remaining permanently above threshold thereafter in 10 of these), with central Time of Emergence (ToE) estimates between 2005 and 2019 (90% intervals 3–29 years wide) and signal-to-noise ratios reaching 5.02. Our state-space dynamic linear modelling detects anthropogenic warming (global mean surface temperature, GMST) in all 16 series-season combinations (strongly correlated records, not independent confirmations), but the North Atlantic Oscillation (NAO) and Atlantic Multidecadal Oscillation (AMO) fingerprints are markedly weaker and less consistent, detected in only 5 and 2 of 16 combinations respectively, with detection concentrated in particular series rather than uniform across all four. Furthermore, our probabilistic attribution shows that exceedance of the historical 90th-percentile threshold is now 1.69–2.20 times more likely than in the 1950–1970 reference period, and post-emergence MHW events have lengthened by up to 174.2%. Our event-scale attribution further indicates that severe cumulative-intensity events in SD22 bottom water are largely anthropogenically forced; the direction and statistical detectability of this signal are robust across the range of intensity thresholds tested, though its magnitude is not. Our extreme-value analysis identifies 10 seasonal extremes over the 75-year record (5 of them since 2010; clustered in a few distinct episodes) that exceed the upper bound of the pre-warming century-scale return level, i.e., events with essentially no counterpart in the historical climate. Altogether, we can hence conclude that the Western Baltic has crossed a climate threshold, and that MHWs of historically unprecedented magnitude have become the new normal.

---

MHWs are discrete, prolonged anomalously warm-water events that cause mass mortality, drive habitat loss, trigger regime shifts in benthic communities, and disrupt commercial fisheries<sup>1,2</sup>. Iconic recent events — including the 2011 Western Australian heatwave that triggered a climate-driven regime shift in temperate kelp ecosystems<sup>3</sup>, the 2013–2015 Northeast Pacific 'Blob' with cascading impacts on plankton, fish and seabirds<sup>4</sup>, and the recurrent mass-mortality outbreaks recorded across the Mediterranean Sea<sup>5</sup> — have established MHWs as a pervasive driver of ecological reorganisation, motivating a standardised intensity-and-naming classification<sup>6</sup>. Globally, MHW frequency, duration and cumulative intensity have risen sharply over the satellite era<sup>7,8</sup>, with anthropogenic warming substantially raising both their probability and intensity<sup>9,10</sup>. The same recent events have moreover catalysed rapid methodological development in the attribution literature, and have established that most major MHWs cannot be understood without accounting for the secular warming background and a small set of large-scale climate modes<sup>11,12</sup>. Nevertheless, formal multi-method attribution frameworks tailored to semi-enclosed seas remain rare.

The Western Baltic Sea, comprising the International Council for the Exploration of the Sea (ICES) sub-divisions (SD) 22 (Belt Sea) and 24 (Arkona Basin), is among the fastest-warming marine regions on Earth<sup>13,14</sup>, with long-term observational and reanalysis records documenting concurrent changes in temperature, salinity and dissolved oxygen across the basin<sup>15</sup>, regional climate assessments synthesising accelerated warming, stratification change and ecosystem-level consequences<sup>16,17</sup>, and the basin further proposed as a "time machine" for the future coastal ocean given its early exposure to warming, eutrophication and other multi-stressor pressures<sup>18</sup>. Its shallow bathymetry, restricted exchange with the North Sea, and pronounced winter-summer stratification render it both ecologically vulnerable<sup>19</sup> and analytically tractable, in that long, depth-resolved daily temperature records are available<sup>20</sup> and thermal forcing covaries with well-characterised external climate drivers (i.e., GMST, NAO and the AMO, the latter exerting a documented multidecadal influence on Baltic SST and salinity<sup>21</sup>). Furthermore, the major Western Baltic fish stocks of cod (*Gadus morhua*) and herring (*Clupea harengus*) are at historically low abundance, and are particularly sensitive to bottom-water warming and to prolonged thermal stress during early life stages<sup>22</sup>. However, most marine MHW attribution work has so far focused on open-ocean SST gridded products<sup>10,11</sup>, while existing Baltic-specific MHW analyses have either characterised event statistics from satellite SST or single recent summers<sup>23,24</sup> or, most recently, decomposed the meteorological and oceanographic drivers of summer and winter MHWs in coupled regional model simulations<sup>25</sup>, but have not delivered a formal multi-method detection-and-attribution (D&A) framework on longer time-scales (>50 years), leaving semi-enclosed seas with mixed continental and oceanic forcing underrepresented.

We here provide a five-layer attribution cascade, applied to four daily temperature series (i.e., surface and bottom in SD22 and SD24) from 1950 to 2024. Our cascade addresses five interlocking questions, namely (i) when the forced signal emerged from natural variability, (ii) which external drivers explain it, (iii) how MHW probability, frequency, duration and intensity have changed, (iv) what fraction of specific severe events is anthropogenically forced, and (v) how unprecedented recent extremes are under non-stationary extreme-value models. Although each individual layer uses methods established in the literature, their integration into a fully reproducible canonical pipeline is itself a methodological contribution of our study.

**Time of Emergence of the forced signal.** We applied a Time-of-Emergence (ToE) analysis following Hawkins and Sutton<sup>26</sup> (i.e., LOWESS smoother with *f* = 0.15, 2σ baseline-noise threshold, 5-year persistence, 1950–1985 primary baseline) and detected emergence of the forced warming signal in 14 of 16 series-season combinations, with central ToE estimates spanning 2005 to 2019; the 90% bootstrap intervals around these estimates are 3 to 29 years wide (median 12), so the central estimates should not be read as precisely resolved dates (see Fig. 1a and Table 1). Because the 16 series–season combinations are strongly correlated (adjacent sub-basins, surface and bottom layers of the same sub-basin, shared regional atmosphere), such counts reflect the consistency of one regional signal rather than 16 independent confirmations (see Limitations). We distinguish *permanent* emergence — the signal stays above the 2σ threshold every year from ToE through 2024 — from a merely transient 5-year exceedance that later re-submerges; 10 of the 14 emerged combinations are permanently emerged under this stricter criterion, while 4 (sd22_surface MAM, sd22_bottom DJF, sd22_bottom JJA, sd24_surface MAM) re-submerge at least once after their initial emergence and are more accurately described by a *first sustained emergence* year rather than a permanent one. We illustrate this directly for the SD22 bottom JJA series in Fig. 1b, whose LOWESS signal re-enters the 2σ envelope during roughly 2011–2015 after first emerging in 2005 — it is one of the four non-permanent combinations, not an artefact of the display. The earliest central estimate, 2005, is shared by three combinations across both series: SD22 bottom in JJA (90% CI 2001 to 2018), SD22 surface in MAM (90% CI 1991 to 2019) and SD24 surface in MAM (90% CI 1990 to 2019). These intervals overlap almost entirely, so the order of emergence among them is not resolved, although earliest emergence is evidently not unique to SD22. The latest central estimate is SON 2019 at the SD24 (the Arkona Basin) bottom (90% CI 2016 to 2020), but the signal emerged by 2024 in only 61% of bootstrap replicates, so that interval's upper limit is a lower bound (Table 1). Two combinations remain non-emerged under our 2σ persistence rule (i.e., SD22 surface JJA and bottom MAM), although both sit just below threshold (SNR = 1.47 and 1.92, respectively). Furthermore, recent-window (2015–2024) signal-to-noise ratios range from 1.47 to 5.02, with the strongest emergence apparent in SD22 bottom SON (SNR = 5.02, see Fig. 1c). Our sensitivity analysis furthermore reveals that the timing of emergence is robust across the three pre-warming baselines (i.e., the 1950–1985 primary, the 1950–1980 conservative and the 1961–1990 WMO standard; median shift 0 and 1 years relative to the primary baseline, respectively). We deliberately excluded a 1986–2010 window from this baseline set, because it postdates the 1988 regime shift and itself contains several of the ToE dates it would otherwise be used to detect (Methods); we instead swept the baseline end-year continuously from 1975 to 1995, start year fixed at 1950 (Fig. 1d). This shows that the number of emerging combinations is not a simple monotonic function of how much of the record the baseline absorbs: it holds near 14 of 16 for end-years before the regime shift, rises briefly as the window extends across it, and falls to 13 of 16 once the baseline extends deep into the already-warmed 1990s. Decoupling the reference level from the noise estimate — computing σ from the 1986–2010 window's detrended residuals while holding μ fixed at the 1950–1985 primary baseline — changes σ by a factor of 0.824 to 1.60 and shifts the ToE year for 10 of 16 combinations (Extended Data Table 6), indicating that σ, not μ, drives most of the recent window's effect on emergence timing. A baseline-length sensitivity holding the end year fixed at 1985 (Extended Data Table 6) finds 14, 14 and 15 of 16 combinations emerged at 36, 30 and 20 years respectively, so length effects on σ are comparable in magnitude to the choice of start date. Separately, Extended Data Table 7 quantifies how far the reference frame itself has moved: relative to the primary baseline, the recent window's mean is shifted by 0.079 to 1.17 °C, with residual variability 0.824× to 1.60× larger — direct evidence against using it as a ToE reference level. Moreover, PELT<sup>27</sup> and Bai–Perron<sup>28</sup> changepoint detection on seasonal means converge on consensus changepoints clustered around 1985 to 1989, which a posteriori supports our choice of the 1950–1985 primary baseline as ending before the 1988 Great Baltic Regime Shift<sup>29</sup>.

![Figure 1](../outputs/figures/main/fig_01_toe.png)

**Fig. 1 | Time of Emergence of the anthropogenic warming signal in the Western Baltic Sea, 1950–2024.** **a**, Time-of-Emergence (ToE) year per temperature series and meteorological season under the 1950–1985 primary baseline; cells marked 'n.e.' did not satisfy the 2σ, 5-year persistence rule. **b**, LOWESS-extracted signal (orange line; smoothing parameter *f* = 0.15) with the emergence threshold (horizontal dashed line at baseline mean + 2σ), illustrated for the SD22 bottom JJA series; the horizontal grey band is the 1950–1985 baseline mean ± 2σ of LOWESS residuals, held fixed rather than recomputed at each year; the vertical solid line marks the central ToE year. **c**, Recent-window (2015–2024) signal-to-noise ratio (SNR) per series–season combination — a descriptive measure of emergence magnitude, not itself the emergence criterion (which is the 2σ, 5-year persistence rule applied in **a**; SNR and the persistence-based ToE outcome can disagree near the threshold, e.g. SD24 bottom SON emerges at SNR = 1.82 while SD22 bottom MAM does not at SNR = 1.92). The horizontal dashed line at SNR = 2 is shown only as a visual reference, not a threshold this panel applies. **d**, Time of Emergence as a continuous function of the baseline end-year (1975–1995, 1-year steps, start year fixed at 1950), one line per series–season combination that remains emerged at a given end-year; the annotated counts give the number of the 16 series–season combinations emerged at the sweep's two extremes. The 1986–2010 window is deliberately excluded from this baseline sweep (Methods) because it postdates the 1988 regime shift and is instead used for the MHW detection climatology and the shifting-baseline diagnostic (Extended Data Table 7). Intervals in **a** (bracketed years) and **b** (shaded band) are 90% intervals from a 5-year block bootstrap of LOWESS residuals around the fitted signal (*n* = 1,000 resamples), computed only from replicates in which emergence occurred by 2024; † marks combinations in which fewer than 95% of replicates emerged, so the upper limit is too early (percentage of replicates emerged per combination in Table 1). No interval is shown for the SNR in **c**. SD22, Belt Sea; SD24, Arkona Basin; DJF, December–February; MAM, March–May; JJA, June–August; SON, September–November.

**Detection and attribution of external drivers.** Within the broader detection-and-attribution framework codified in IPCC AR5<sup>31</sup> and reviewed for individual events by Otto<sup>32</sup>, we then decomposed the forced signal using a state-space dynamic linear model (DLM, KFAS implementation<sup>30</sup>), comprising a random-walk latent level plus a regression coefficient γ on each external driver, fitted separately per (series × season × driver) combination with an optimal lag. Our DLM separates confounded slow trends, which are absorbed into the latent level, from driver-specific concurrent variability, and hence provides a more conservative attribution than a direct regression. Total Least Squares regression and proxy optimal fingerprinting are reported as Extended Data sensitivities. We found that NAO scaling factors (i.e., γ > 0, 90% CI excludes zero) are detected in 5 of 16 combinations (Fig. 2a, b), with γ ranging from -0.206 to 0.779 — concentrated in SD22 surface (3 of its 4 seasons) and in winter for the other series, rather than uniformly across all four series, and undetected in any season for SD22 bottom; the wintertime pattern where it does appear is consistent with the advective heat-flux mechanism for Baltic winter MHWs identified by Gröger *et al.*<sup>25</sup>. AMO γ values range from -0.399 to 1.06 (2 of 16), broadly consistent with the multidecadal AMO signature on Baltic hydrography reported by previous regional climate-model work<sup>21</sup>. Notably, GMST is largely absorbed into the random-walk level by construction of the DLM, with γ values ranging from 0.586 to 2.45 (16 of 16 detected), and acting as the dominant background trend rather than as a year-to-year modulator. Because the split between a driver and the random-walk level is governed by their estimated variance ratio, we report Q/H for every seasonal fit, finding it ranges from 0.000 to 1.06; this identification is not always tight. The checks that follow (Extended Data Table 13) were run on the annual-series DLM, not on the seasonal fits that feed the counterfactual. In the annual fits γ~AMO~ is negative in all four series and flips sign without the latent level (4 of 4 series; 4 of 12 series × driver combinations overall), whereas in the seasonal headline fits it is positive in every series median. Its sign was not tested for robustness there, so the seasonal γ~AMO~ (detected in 2 of 16 combinations) should be read as weakly constrained. Refitting the annual fits with Q fixed (rather than ML-estimated) across a five-order-of-magnitude grid of Q/H ratios moves γ by as much as 0.926 within a single (series × driver) combination (sd22_bottom/GMST) and as little as 0.067 in the most stable combination (Extended Data Table 13) — the annual γ should be read as conditional on the maximum-likelihood Q/H split rather than as a value the data pin down independent of it. Repeating the NAO and AMO fits at a fixed, physically motivated lag (NAO 1 year, AMO 3 years) rather than the RMSE-searched lag gives 3 of 32 combinations detected, against 7 of 32 under the searched lag (Extended Data Table 12) — most of the searched-lag detections do not survive a fixed, physically motivated lag, consistent with data-adaptive lag selection inflating both γ and the apparent detection rate.

We furthermore implemented a counterfactual reconstruction that removes the GMST and AMO contributions from each daily series using season-specific seasonal-DLM γ values (Methods). Our reconstruction shows that the mean attributable MHW burden rises decade on decade for three of the four series, with the exception of SD22 bottom, which dips from the 2000s to the 2010s before rising again in the 2020s (Fig. 2c); this dip is present under both the season-specific and the original median-γ construction alike, so it is not an artefact of the γ-handling choice tested here and remains unexplained. Observed MHW frequency separates from the counterfactual climate from around 1988–1990 onward — coinciding with the 1988 Great Baltic Regime Shift — and becomes consistently and increasingly elevated from the mid-1990s (Fig. 2d), accumulating to 494 to 694 attributable MHW days per series over the post-2010 period. This is 0.180% to 13.79% lower than the original series-wide median-γ construction, and a further 5.06% to 17.62% lower again under a variant excluding statistically undetected (series × season × driver) combinations (Extended Data Table 11) — both refinements make the estimate more conservative, not less.

![Figure 2](../outputs/figures/main/fig_02_fingerprinting.png)

**Fig. 2 | Detection and attribution of the forced warming signal via state-space dynamic linear modelling and counterfactual reconstruction.** **a**, Median dynamic linear model (DLM) regression coefficient γ per series and driver; whiskers span the seasonal min–max range (not a confidence interval, so a whisker that clears zero does not by itself imply detection - filled points mark a (series × driver) with at least one individually detected season, open points mark none, per Extended Data Table 1). **b**, Per-(series × season × driver) γ heatmap for the three drivers tested (global mean surface temperature, GMST; North Atlantic Oscillation, NAO; Atlantic Multidecadal Oscillation, AMO); cell values are point estimates, warm/cool colours denote positive/negative scaling; series are ordered identically to **a**. **c**, Mean attributable marine-heatwave (MHW) days per year within each decade (1950s to 2020s, the 2020s bin covering 2020 to 2024) for each series, where attributable days are the difference in MHW days detected on the observed and on the GMST/AMO-removed counterfactual series; the near-zero and occasionally negative pre-1980 values reflect the method's noise floor before the forced signal separates from it, not an artefact. **d**, Mean annual MHW days across the four series for the observed (red) and counterfactual (grey) climates; shaded bands give the across-series min-max range (a ±1 s.d. envelope is a weak summary at *n* = 4 series and can extend below the physical zero floor for a day-count; the min-max range respects it). MHWs are detected following Hobday *et al.* (day-of-year 90th-percentile threshold over the 1986–2010 climatology, 11-day window, ≥ 5 consecutive days). DLM regression coefficients are fitted per (series × season × driver) at the lag minimising RMSE (NAO 0–2 yr; AMO 0–5 yr).

**Marine-heatwave risk shift.** Furthermore, we conducted a probabilistic attribution following Stott *et al.*<sup>33</sup> (i.e., 1950–1970 reference period, 2010–2024 current period, 90th percentile of reference) and obtained probability ratios of 1.69 to 2.20 (90% block-bootstrap CI 1.20 to 3.00 across series, decorrelation block lengths 31 to 90 days; Methods) and FAR values of 0.408 to 0.546 across the four series (Fig. 3a). Kolmogorov-Smirnov tests reject distributional equivalence at *P* < 10^−70^ for every series, hence demonstrating that the distribution shift is robust. Moreover, our comparison of MHW events detected via the Hobday *et al.*<sup>34</sup> hierarchical definition before and after each series-specific median ToE year revealed that the post-emergence rate of MHW events per year is consistently elevated (i.e., risk ratios 3.24 to 4.32 across series, Fig. 3b). Mean MHW duration has increased by 22.31 to 174.2% across series, with bottom waters showing the largest relative changes (Fig. 3c); because duration is strongly right-skewed, dominated by a few long events, we also report the median change, 29.17 to 220.8% (Extended Data Table 2), which is more robust to that skew than the mean. Our generalised extreme value (GEV) analysis on annual maximum seasonal anomalies furthermore confirms that the upper tail of the temperature distribution has lengthened (Fig. 3d).

![Figure 3](../outputs/figures/main/fig_03_mhw_risk.png)

**Fig. 3 | Probabilistic and event-rate attribution of the marine-heatwave risk shift.** **a**, Probability ratio (PR) per series for exceedance of the 90th percentile of the 1950–1970 reference daily-temperature distribution, evaluated over the 2010–2024 current period; error bars are 90% block-bootstrap confidence intervals (*n* = 10,000 resamples of contiguous blocks sized to each series' decorrelation timescale; Methods), the horizontal dashed line marks unchanged risk (PR = 1). **b**, Marine-heatwave (MHW) event rate (events per year) before (light) and after (dark) the series-specific median Time-of-Emergence year, with the post/pre risk ratio annotated above each bar pair. **c**, Distribution of individual MHW durations (days, log scale) pre versus post Time of Emergence, shown as split violins per series (pre-ToE left half, post-ToE right half); horizontal lines mark the 25th, 50th (median) and 75th percentiles. **d**, Generalised extreme value (GEV) return-level curves fitted by maximum likelihood to annual maximum seasonal anomalies per (series × season); points are observed annual maxima and shaded ribbons give 95% profile-likelihood confidence intervals. Return periods exceeding the number of annual maxima available to a given fit are extrapolations of the fitted tail beyond the observed record (Extended Data Table 10) and should be read with that caveat. SD22, Belt Sea; SD24, Arkona Basin.

**Event-scale attribution.** We subsequently applied the conditional (storyline-style) event attribution protocol of Philip *et al.*<sup>36</sup> to the annual cumulative MHW intensity (i.e., *E*~2~ in °C-days). A generalised additive model (GAM) with a smooth s(year, *k* = 8) and REML estimation was fitted to capture the secular trend in *E*~2~, and the de-forced residuals plus the 1982–2000 mean were used to form the counterfactual time series. For the SD22 bottom water series, which is of particular ecological concern because deep-water MHWs interact with the Baltic's bottom-oxygen problem, our analysis revealed a probability ratio for *E*~2~ ≥ 150 °C-days in the 2014–2024 factual period of PR = 15 (95% bootstrap CI 9 to 21), with FAR = 0.933 (0.889 to 0.952, Fig. 4d), from a GAM smooth with 5.72 effective degrees of freedom (of a maximum of 7 for *k* = 8). Furthermore, our threshold-sensitivity analysis across *E*~2~ = 60 to 200 °C-days shows that the *direction* and statistical *detectability* of the effect are robust to the choice of intensity threshold — the 95% bootstrap CI excludes PR = 1 at every threshold tested (Fig. 4b) — but the *magnitude* is not: SD22 bottom PR rises from 2.7 near the lower thresholds to a plateau of 15 above a step change between 130 and 140 °C-days. The 150 °C-days headline threshold was fixed in the analysis configuration before the threshold-sensitivity grid was computed, rather than selected after seeing where it falls relative to the step; it happens to sit just inside the upper plateau, which is why the headline PR (15) is close to the plateau value rather than the lower-threshold value (2.7) — Fig. 4b, c report the full threshold dependence so this can be read in context rather than taken as a single number. Repeating the de-forcing and PR calculation under three alternative trend specifications (Extended Data Table 8) shows that the SD22 bottom headline PR is unchanged under a less flexible GAM (*k* = 4 or *k* = 6 give the same PR = 15 as *k* = 8) and under a monotone isotonic trend with no smoothing parameter at all, but collapses to 1.36 under a strictly linear trend. The headline result is therefore robust to the smoothing flexibility afforded to the GAM, but depends on the secular *E*~2~ trend genuinely accelerating rather than increasing at a constant rate — a linear trend is rejected by the data (Extended Data Table 8), not assumed away by the choice of *k*.

![Figure 4](../outputs/figures/main/fig_04_event_attribution.png)

**Fig. 4 | Event-scale attribution of severe cumulative-intensity marine heatwaves via GAM de-forcing.** **a**, Annual cumulative MHW intensity *E*~2~ (°C-days, grey bars) for the SD22 bottom series; the secular trend (red line) is fitted with a generalised additive model (GAM) using a smooth term *s*(year, *k* = 8) estimated by REML, and the de-forced counterfactual (green dashed) is constructed as the 1982–2000 mean plus the GAM residuals and floored at zero, as a cumulative intensity cannot be negative. **b**, Probability ratio (PR) for *E*~2~ exceedance over the 2014–2024 factual period relative to the de-forced counterfactual, as a function of the *E*~2~ threshold (60–200 °C-days, step 10), shown in one panel per series (note the independent PR axes), with shaded ribbons giving 95% bootstrap confidence intervals (*n* = 1,000 resamples, Haldane–Anscombe continuity correction). **c**, As **b** but for the Fraction of Attributable Risk (FAR = 1 − 1/PR), on a common axis. **d**, Headline summary: PR per series at the *E*~2~ = 150 °C-days threshold (points, with FAR annotated above each), with horizontal whiskers giving 95% bootstrap confidence intervals (*n* = 5,000) and the vertical dashed line marking no change in risk (PR = 1). The SD22 (Belt Sea) bottom-water result (PR = 15, FAR = 0.933) is the focal severe-event attribution of the study; its wide confidence interval and the threshold dependence evident in **b**, **c** should be read alongside the point estimate.

**Record-shattering extremes.** Finally, following the pre-warming-reference logic of Fischer *et al.*<sup>37</sup>, we classified each post-1985 season-year against the extreme-value distribution of the 1950–1985 baseline period. Because a 1,000-year return level cannot be estimated reliably from the roughly 36 baseline maxima, we set the record-shattering threshold at the upper 95% confidence limit (profile likelihood where it converges, otherwise the normal approximation; Methods) of the 100-year return level of a tail-stabilised (Gumbel) fit, so that recent maxima are judged against what was, in the pre-warming climate, a conservatively estimated century-scale expectation. Across all four series and four seasons, our analysis identified 10 record-shattering events under this baseline-stationary classification (Fig. 5a, d), 5 of them since 2010 — a disproportionate share of the 15-year post-2010 period relative to the 40-year 1986–2024 classification window as a whole, though not the numerical majority of the total count. Most of these events fall in SD22 bottom in successive recent seasons (Fig. 5d), so they represent fewer distinct episodes than events. As a check on how much this depends on using the upper confidence bound rather than the point estimate of the return level, we also recounted exceedances against the point estimate alone, giving 34 events (Extended Data Table 10) — the finding is not merely an artefact of extrapolating to the CI's upper edge. We separately estimated the GEV shape parameter ξ for all 16 series-season combinations (Extended Data Table 10): ξ ranges from -0.389 to 0.050 (14 negative, 2 positive), and pooling ξ within each series across its four seasons — testing whether the sign changes across seasons of the same basin reflect a genuine seasonal difference or per-season estimation noise from ~75 maxima — gives a narrower pooled range of -0.218 to -0.039 (Extended Data Table 10). We flag any return period beyond the number of annual maxima available as an extrapolation of the fitted tail rather than an interpolation within the observed record (64 such return-period estimates across all fits; Fig. 3d, Methods). Furthermore, the non-stationary GEV (with linearly time-varying location parameter μ(*t*) = μ~0~ + μ~1~·*t*) yields a statistically detectable location trend for several series-season combinations (i.e., positive μ~1~ slope with *P* < 0.05 under a likelihood-ratio test against the stationary model, Fig. 5b) — 16 of 16 combinations — and AIC agrees, favouring the non-stationary model in 16 of 16 cases (ΔAIC = AIC~non-stationary~ − AIC~stationary~ ranging from -41.12 to -6.11; Extended Data Table 4, Methods). All non-stationary fits reported successful optimiser convergence, but because local convergence does not guarantee the global optimum, we additionally refitted each from 5 jittered starting values; this found a better log-likelihood than the original fit in 10 of 16 cases (we report the best fit found throughout). Comparing each year against its *time-varying* 100-year return level under this non-stationary fit yields a stricter, trend-aware count of 4 events, which we report alongside the baseline-stationary result rather than as a sensitivity (Extended Data Table 5).

![Figure 5](../outputs/figures/main/fig_05_record_shattering.png)

**Fig. 5 | Record-shattering extremes under baseline-stationary and non-stationary GEV classifications.** **a**, Year-by-year classification per (series × season), applied to post-1985 years against the 1950–1985 baseline: *normal* (annual maximum below the baseline 10-year return level), *elevated* (up to the baseline-period maximum), *record-breaking* (exceeding the baseline-period maximum) and *record-shattering* (exceeding the upper 95% CI of the baseline 100-year return level of a tail-stabilised Gumbel fit). Baseline (1950–1985) years, to the left of the dashed vertical line, serve as the reference and appear as normal or elevated only; in these years elevated marks exceedance of the baseline 10-year return level, not a record. **b**, Estimated location-parameter slope μ~1~ per (series × season) from the *non-stationary* GEV with linearly time-varying location μ(*t*) = μ~0~ + μ~1~·*t* fitted to the full 1950–2024 series; positive μ~1~ indicates a shifting upper tail. Fill encodes ΔAIC (non-stationary AIC minus stationary AIC; negative values favour the non-stationary model). The likelihood-ratio test is significant (*P* < 0.05) in all 16 combinations and AIC agrees in all 16 (Extended Data Table 4, Methods), but the strength of support varies considerably (ΔAIC from −41 to −6), which the continuous fill makes visible. **c**, SD22 bottom DJF annual maximum anomaly time series (points) with the headline baseline-stationary record-shattering threshold (upper 95% CI of the 100-year return level, red dashed line); post-1985 points exceeding it are classified as record-shattering. The DJF (December–February) bottom-water series is shown because it captures a coherent post-2010 cluster of record-shattering winters in the Belt Sea bottom layer; equivalent panels for the other 15 series–season combinations are derivable from the underlying classification table. **d**, Total record-shattering count per (series × season) over the post-1985 classification window (1986–2024) under the baseline-stationary classification (10 events in total). The co-headline non-stationary classification (4 events) is reported in Extended Data Table 5. SD22, Belt Sea; SD24, Arkona Basin.

## Discussion

The convergence of our five attribution layers presents an internally consistent picture of the Western Baltic Sea entering a new thermal regime. The forced warming signal has emerged in nearly all series-season combinations (14 of 16, of which 10 remain permanently above threshold), is detectable in fingerprints of NAO and AMO (and absorbed into the secular trend by GMST), has shifted the temperature distribution by a factor of 1.69 to 2.20 at the 90th percentile, has nearly doubled or tripled MHW duration in bottom waters, has produced cumulative-intensity events whose anthropogenic attribution is robust to the choice of threshold, and has accumulated 10 record-shattering exceedances of the pre-warming 100-year return level. We hence consider the bottom-water early-emergence pattern (i.e., SD22 bottom JJA emerging at 2005, with SNR reaching 5.02 in SON) particularly striking, since the deepest refugial habitats, which were historically buffered by stratification and slow heat penetration, have apparently lost their climate buffer first.

The choice between baseline-stationary and non-stationary classification of record-shattering events is, in our view, not merely a methodological detail, but a substantive scientific position. A baseline-stationary classification asks *how unprecedented today's extremes are against the pre-warming climate*, while a non-stationary classification asks *whether today's extremes are outpacing even the warming trend itself*. We report both as co-headline results rather than privileging one, since they answer complementary questions. The baseline-stationary framing is the one canonically associated with the term "record-shattering" since Fischer *et al.*<sup>37</sup>, and it aligns with the rest of our cascade — Time of Emergence, probability ratios at the 90th percentile, the GAM-de-forced *E*<sub>2</sub> attribution — which likewise contrasts the contemporary climate against an explicitly pre-warming reference. Both the likelihood-ratio test (16 of 16 series–season combinations) and AIC (16 of 16) support a time-varying location parameter (Extended Data Table 4), which is why we reference the classification to the 1950–1985 baseline rather than to a full-record stationary fit, whose tail would already include the warming it is meant to be compared against. The 10 baseline-stationary events thus quantify the loss of pre-warming extreme-value structure, while the 4 non-stationary events provide a strict, trend-aware lower bound on the same phenomenon.

The post-emergence near-tripling of MHW duration in bottom waters (up to +174.2% in SD22 bottom) is ecologically consequential. Recent global syntheses link sustained warming and prolonged thermal extremes to mass mortality, regime shifts and substrate-level community reorganisation in benthic ecosystems<sup>2,3,5</sup>, and the Western Baltic — where cod populations are at historically low abundance<sup>22</sup> — sits at exactly the bathymetric and thermal regime where such effects can propagate up the food web. Bottom-water MHWs in the Baltic likely interact compoundingly with the century-scale deoxygenation of the basin<sup>38</sup> and the secular strengthening of basin-wide stratification<sup>18,39</sup>, since warmer water holds less oxygen and metabolic demand increases with temperature; the same stratification trend that buffers surface-warming penetration is what makes bottom-water exposure, once established, persistent. Furthermore, spring (MAM) temperature anomalies coincide with critical larval development windows for multiple commercial species<sup>19</sup>. Consequently, the depth-dependence of warming, with bottom waters emerging earlier than surface waters in SD22, suggests that monitoring programmes focused on sea-surface temperature alone systematically underestimate the timing and severity of climate impacts in the deep and ecologically critical layers.

Our detection-and-attribution framework does not explicitly model several plausible confounders. The Baltic Sea Oscillation, a regional atmospheric circulation mode distinct from the basin-scale NAO<sup>49</sup>, could contribute variability that our NAO/AMO/GMST decomposition would otherwise misattribute or leave undetected. European aerosol brightening — the reduction in anthropogenic aerosol loading and corresponding increase in surface solar radiation since the 1980s<sup>50</sup> — is a further regional forcing on Baltic surface heat flux that our driver set does not represent, and that plausibly correlates in time with the GMST trend we do attribute to. Relatedly, GMST and AMO are not statistically independent over the 20th century<sup>51</sup>, so our DLM's γ~GMST~ and γ~AMO~ coefficients should be read as a decomposition conditional on the model's specification (Methods) rather than as two independent, additively separable physical contributions — a caveat reinforced by our finding that the AMO fingerprint's sign in the annual-series fits depends on whether the latent level is included, a check we did not repeat on the seasonal fits whose γ~AMO~ enters the counterfactual (Methods, "Detection and attribution of external drivers").

A further limitation concerns the apparent number of independent lines of evidence. SD22 and SD24 are adjacent sub-basins; each contributes a surface and a bottom series from the same sub-basin, all spatially averaged and driven by the same regional atmosphere, and each series is analysed in four seasons. The 16 series–season combinations are therefore strongly dependent, and the effective number of independent units is substantially smaller than 16 (we did not estimate it formally). Counts such as "emerged in 14 of 16" or "detected in all 16" accordingly describe the consistency of one regional signal across correlated records, not 16 independent confirmations, and we apply no multiplicity correction. The record-shattering events are similarly clustered rather than independent: most occur in SD22 bottom, in successive recent seasons (Fig. 5d), so the number of events overstates the number of distinct episodes. The differences between series that we do report (for example SD22 versus SD24 emergence in Fig. 1a, and the series-specific NAO detection in Fig. 2) are therefore the more informative use of the individual combinations.

Beyond the Western Baltic, our framework also illustrates a more general gap in the global MHW attribution literature. The dominant focus of the field on open-ocean SST gridded products<sup>10,11</sup> has left semi-enclosed and shelf seas — where ecological stakes are concentrated, where sub-basin heterogeneity confounds gridded analyses, and where mixed continental–oceanic forcing complicates standard fingerprinting — systematically underrepresented in formal D&A. The driver-decomposition work of Gröger *et al.*<sup>25</sup> has recently shown that summer and winter Baltic MHWs are forced by mechanistically distinct atmospheric pathways (Scandinavian blocking versus advective heat flux from the North Atlantic); our long-record DLM places that mechanistic picture inside an explicit detection-and-attribution scaffolding that, in principle, transports to other long depth-resolved temperature records (e.g., Mediterranean, North Sea, Baltic–North Sea transition, Yellow Sea), with the only Baltic-specific input being the regional climate-mode set and the regional baseline window. From a policy and management perspective, the documented near-doubling of probability ratios at the 90th percentile and the post-emergence near-tripling of bottom-water MHW duration imply that current Baltic Sea governance — encompassing the HELCOM Baltic Sea Action Plan, the Marine Strategy Framework Directive, and the EU Common Fisheries Policy — operates under a thermal regime that is no longer represented by the historical reference period<sup>16,17</sup>. In practice, fisheries advice for Western Baltic stocks should incorporate bottom-water thermal stress alongside the conventional spawning-stock biomass and recruitment metrics, and operational monitoring should explicitly resolve the bottom layer rather than rely on satellite SST as a proxy.

Several limitations of our study should however be acknowledged. The four temperature series are spatial averages over ICES sub-divisions, and finer-scale heterogeneity — including coastal upwelling cells, sill-driven stratification fronts, and Major Baltic Inflow signatures — requires high-resolution oceanographic modelling<sup>40,41</sup>. Furthermore, our framework provides empirical attribution to the observed external drivers (GMST, NAO, AMO), not to specific emission pathways, the latter of which would require coupled Earth-system-model ensembles<sup>40</sup>. Compound extremes — MHWs co-occurring with deoxygenation, salinity anomalies, or wind-driven downwelling — almost certainly deserve dedicated multi-stressor analysis, and an extension to biological response variables (e.g., recruitment, growth, distribution shifts) would close the climate-to-ecosystem-impact chain. The five-layer cascade presented here, anchored in 75 years of daily depth-resolved temperature and modular by attribution layer, is positioned to absorb these extensions without rebuilding the underlying detection-and-attribution scaffolding.

---

**Table 1 | Time of Emergence per series and season under the 1950–1985 primary baseline.** Year of emergence with 90% block-bootstrap interval, percentage of bootstrap replicates in which emergence occurred by 2024, and signal-to-noise ratio (2015–2024 mean signal anomaly relative to baseline σ). 'n.e.' = not emerged under the 2σ persistence rule. Intervals are computed only from replicates in which emergence occurred by 2024; replicates in which the signal had not emerged by the end of the record are excluded, not counted as "later than 2024". † Where fewer than 95% of replicates emerged, the upper limit is therefore too early and the interval should be read as a lower bound on the true range. For 'n.e.' rows only a lower bound is shown, and no interval is given where fewer than 50 replicates emerged. `permanent` = yes if the signal stays above the 2σ threshold every year from ToE through 2024; where no, the listed year marks first sustained emergence rather than permanent emergence (Methods).

| series_id | season | toe_year | ci_90 | pct_emerged | snr | permanent |
|---|---|---|---|---|---|---|
| sd22_surface | DJF | 2015 | 2003–2019 | 97.8% | 2.99 | yes |
| sd22_surface | JJA | n.e. | not estimable† | 1.2% | 1.47 | — |
| sd22_surface | MAM | 2005 | 1991–2019 | 96.7% | 2.88 | no |
| sd22_surface | SON | 2015 | 2009–2018 | 99.9% | 2.91 | yes |
| sd22_bottom | DJF | 2006 | 1998–2015 | 100.0% | 3.54 | no |
| sd22_bottom | JJA | 2005 | 2001–2018 | 100.0% | 3.20 | no |
| sd22_bottom | MAM | n.e. | ≥2002 (lower bound only)† | 66.0% | 1.92 | — |
| sd22_bottom | SON | 2016 | 2014–2017 | 100.0% | 5.02 | yes |
| sd24_surface | DJF | 2015 | 2008–2018 | 98.6% | 2.82 | yes |
| sd24_surface | JJA | 2018 | 2015–2020† | 38.4% | 2.14 | yes |
| sd24_surface | MAM | 2005 | 1990–2019 | 97.1% | 3.26 | no |
| sd24_surface | SON | 2017 | 2013–2020 | 98.2% | 2.31 | yes |
| sd24_bottom | DJF | 2014 | 2002–2016 | 99.9% | 3.08 | yes |
| sd24_bottom | JJA | 2018 | 2016–2020† | 49.9% | 2.02 | yes |
| sd24_bottom | MAM | 2014 | 1989–2018 | 98.9% | 3.28 | yes |
| sd24_bottom | SON | 2019 | 2016–2020† | 61.4% | 1.82 | yes |

---

## Online content

Any methods, additional references, Nature Research reporting summaries, source data, extended data, supplementary information, acknowledgements, peer review information, details of author contributions and competing interests, and statements of data and code availability are available at [DOI to be added].

---

## Methods

### Data

Daily mean water temperatures for ICES Subdivisions 22 and 24, surface and bottom layers, 1950-01-01 to 2024-12-31 (n = 27,394 daily values per series), broadly consistent with previously published basin-wide assessments of long-term Baltic temperature, salinity and oxygen variability<sup>15</sup>. [**Model/reanalysis product name, version, forcing period and known regional biases at sub-divisional spatial-average scale — TBD.** Neither this repository's data-provenance record (`outputs/tables/data_provenance.csv`, a file-inventory audit, not a product citation) nor its analysis code names the underlying model or reanalysis product; this needs to be supplied by whoever generated/sourced the daily temperature series before submission, per the reviewer's "Critical" flag on data provenance.] Quality-controlled to a physical range of −2 to 30 °C; canonical input layer with provenance documented in `outputs/tables/data_provenance.csv` and quality-control results in `outputs/reports/data_qc_report.md`. External climate-driver indices: GMST anomaly (HadCRUT5-equivalent), NAO and AMO (monthly).

### Time of Emergence

We quantified the Time of Emergence (ToE) of the forced warming signal following the signal-to-noise framework of Hawkins and Sutton<sup>26</sup>, in which the forced signal is regarded as emerged once it exceeds the amplitude of the underlying natural variability. For each (series × season × baseline) combination we first required a seasonal mean to rest on at least 60% calendar-day completeness, and we then extracted the low-frequency signal with a locally weighted regression smoother (LOWESS, span *f* = 0.15)<sup>42</sup>, a span chosen to retain multidecadal structure while suppressing interannual noise. We defined the natural-variability envelope as 2σ of the LOWESS-residual variability computed within the baseline window, and we regarded the signal as emerged in the first year from which it exceeded this threshold for at least five consecutive years, so that transient excursions do not qualify. This 5-year rule detects the first *sustained* exceedance but does not by itself guarantee the signal remains above threshold afterward; we therefore separately flagged emergence as *permanent* only where the signal stays above threshold in every subsequent year through 2024, and report the ToE year as marking first sustained emergence rather than permanent emergence wherever a later re-submergence occurs. We derived 90% confidence intervals on the emergence year from a 5-year block bootstrap of the residuals (*n* = 1,000 resamples), which preserves the short-range temporal autocorrelation of the series. Replicates in which the smoothed signal does not meet the emergence criterion by 2024 have no emergence year; these are excluded when the interval is computed and their share is reported in Table 1 ('% replicates emerged'). Because such replicates are right-censored (emergence would occur after 2024) rather than missing at random, the interval's upper limit is biased early wherever more than 5% of replicates are excluded, and the interval then understates the uncertainty; those cases are flagged in Fig. 1a and Table 1. The bootstrap resamples residuals around the fitted LOWESS signal, re-estimating the smoother and the baseline mean and σ in each replicate, so it does not propagate uncertainty in the shape of the signal itself. Furthermore, because the emergence year depends on the reference climate against which variability is measured, we repeated the analysis under three pre-warming baselines: the 1950–1985 primary baseline (informed by our changepoint analysis), a 1950–1980 conservative baseline, and the 1961–1990 WMO-standard baseline. We deliberately did not use a 1986–2010 window as a ToE reference baseline, because it postdates the 1988 Great Baltic Regime Shift, contains much of the warming being detected, and contains several of the ToE dates it would otherwise be used to detect (e.g. SD22 surface MAM 2005, SD22 bottom DJF 2006); any apparent ToE delay under such a window is an arithmetic consequence of a shifted reference level rather than a robustness finding. We instead relocated the 1986–2010 window to two roles for which it is legitimate: the marine-heatwave detection climatology (see MHW detection below) and a standalone shifting-baseline diagnostic (Extended Data Table 7) that quantifies how far the reference frame itself has moved, rather than using it to redefine the ToE estimand.

To separate the ToE baseline's two roles — the reference level μ and the natural-variability amplitude σ — we additionally decoupled them: μ was always computed from a pre-warming baseline, while σ was computed from detrended LOWESS residuals within a window that could differ from μ's, including 1986–2010. This lets a recent window inform the noise estimate without contaminating the reference level itself. We also tested a baseline-length sensitivity, holding the end year fixed at 1985 and varying the start year (1950, 1956 and 1966, giving 36-, 30- and 20-year windows), to separate length effects on σ from start-date effects; σ per window is reported in Extended Data Table 6. Finally, rather than comparing ToE under three discrete baselines, we characterised its sensitivity as a continuous function of the baseline end-year, sweeping the end year from 1975 to 1995 in 1-year steps with the start year fixed at 1950 (Fig. 1d).

### Changepoint analysis

To locate abrupt shifts in the mean temperature regime, and thereby to justify the pre-shift baseline window objectively rather than by assumption, we applied two structurally independent changepoint methods to the seasonal means. We first used the Pruned Exact Linear Time (PELT) algorithm for joint changes in mean and variance (`changepoint::cpt.meanvar`<sup>27</sup>) with the modified Bayesian information criterion penalty and a minimum segment length of five years, and we then applied the Bai and Perron structural-break estimator (`strucchange::breakpoints`<sup>28</sup>), which instead detects breaks within a least-squares regression framework. We defined consensus changepoints as years flagged by both methods within a ±2-year tolerance, so that only breaks robust to the underlying detection principle are retained. This consensus, clustered around the late 1980s, hence motivates our choice of the 1950–1985 primary baseline as ending before the 1988 Great Baltic Regime Shift<sup>29</sup>.

### Detection and attribution

Our attribution follows the detection-and-attribution tradition codified in IPCC AR5<sup>31</sup>, in which the observed record is expressed as a scaled combination of externally forced response patterns plus internal variability<sup>43</sup>. Rather than the classical generalised-least-squares fingerprinting of Allen and Stott<sup>44</sup> and its regularised extension<sup>45</sup>, which are designed for spatial, model-derived response patterns, we used a state-space dynamic linear model (DLM, `KFAS`<sup>30</sup>) adapted to the temporal structure of our four long point series. We modelled each series as *y*~*t*~ = α~*t*~ + γ *x*~*t*~ + ε~*t*~ with a random-walk latent level α~*t*~ = α~*t−*1~ + η~*t*~, and we fixed the state variance of the regression coefficient to zero so that γ remains constant in time — a deliberately conservative choice, since it forces any time-varying relationship between driver and temperature to be absorbed by the (separately estimated) latent level rather than by γ itself, rather than an unexamined default. We estimated all other parameters, including the level's state variance Q and the observation variance H, by maximum likelihood through the Kalman filter and smoother. Because the random-walk level and a slowly evolving driver like GMST can be difficult to separate from 75 years of data alone, and the split between them is governed by the estimated Q/H ratio, we record Q/H for every (series × season × driver) fit and test the identification with two further sensitivities: refitting with no latent level at all, and refitting with Q *fixed* (rather than estimated) across a grid of Q/H ratios spanning five orders of magnitude. Both sensitivities were run on the annual-series fits, not on the seasonal fits, and are reported in Extended Data Table 13. The random-walk level absorbs the confounded slow trends, so that γ isolates the concurrent driver-specific variability and hence yields a more conservative attribution than a direct regression. For the seasonal analysis we fitted the regression separately for each (series × season × driver) over a lag grid (NAO 0 to 2 years, AMO 0 to 5 years), retaining the lag that minimises the RMSE, and we took the per-(series × driver) headline γ as the median of the four seasonal estimates. Because this data-adaptive lag selection has no correction for the resulting selection bias, we additionally report a fixed-lag sensitivity (NAO lag 1 year, AMO lag 3 years — physically motivated: NAO's atmospheric influence on sea temperature is closer to immediate, AMO's basin-scale thermal inertia acts over a few years) alongside the searched-lag headline for every (series × season) combination (Extended Data Table 12). Furthermore, we reported Total Least Squares regression (an errors-in-variables estimator solved by singular value decomposition<sup>44</sup>) and a proxy optimal-fingerprinting analysis (smoothing-spline forced signal with circular-block-bootstrap confidence intervals) as Extended Data sensitivities.

### Counterfactual reconstruction

We complemented the scaling-factor attribution with a counterfactual, or storyline<sup>35</sup>, reconstruction that estimates the marine-heatwave burden that would have arisen in the absence of the attributed forcing. We constructed the daily counterfactual temperature as *T*~cf~(*t*) = *T*~obs~(*t*) − Σ~*d*~ γ~*d*,*s*(*t*)~ (driver~*d*~(*t*) − μ~*d*~), where *d* runs over the two dominant drivers (i.e., GMST and AMO), *s*(*t*) is the meteorological season of day *t*, γ~*d*,*s*~ is the (series × season × driver) DLM coefficient applied to the days of season *s* — rather than a single series-wide median applied uniformly across the year, since the seasonal DLM coefficients themselves vary by up to a factor of ~3 across seasons of the same series (e.g. sd24_bottom GMST: 0.878–2.446) and a median obscures that the forcing is itself seasonal — μ~*d*~ is the mean of driver *d* over the 1950–1985 baseline, and the monthly driver indices are linearly interpolated to daily resolution. This subtraction hence removes the low-frequency, driver-congruent component of the warming while leaving the weather-scale variability intact. We then detected MHWs on both the observed and the counterfactual series under the same threshold definition<sup>34</sup>, and we defined the attributable MHW burden as the difference in MHW days per year between the two. As sensitivities (Extended Data Table 11) we compare this season-specific headline against (i) the original series-wide median-γ construction, and (ii) a variant that zeroes γ~*d*,*s*~ for any (series × season × driver) combination not statistically detected (90% CI excludes zero) in the seasonal DLM, rather than subtracting a coefficient that is not distinguishable from zero — e.g. sd22_bottom AMO has zero detected seasons in the headline fingerprinting summary, yet a nonzero γ would otherwise still be subtracted from every day of every season for that series.

### Probabilistic attribution

We quantified the change in marine-heatwave likelihood with the probability-ratio framework that underpins probabilistic event attribution<sup>33,36</sup>. We defined the exceedance threshold as the 90th percentile of the 1950–1970 reference daily-temperature distribution, and we computed the probability ratio as PR = *P*~1~ / *P*~0~, where *P*~0~ is the exceedance probability in the reference period and *P*~1~ that in the current 2010–2024 period, with the fraction of attributable risk FAR = 1 − 1/PR. Daily sea temperature is strongly autocorrelated, so we obtained confidence intervals from a block bootstrap (*n* = 10,000) rather than resampling individual days as if independent: for each series and period we estimated a decorrelation timescale from the autocorrelation function of the day-of-year-deseasonalized anomaly (the first lag at which it drops below 1/*e*; deseasonalizing first avoids conflating genuine synoptic-scale persistence with the trivial correlation induced by the annual cycle itself), and resampled contiguous blocks of that length with replacement, which preserves short-range temporal structure within blocks while breaking it across block boundaries — the same block-resampling logic already used for the Time-of-Emergence confidence intervals. Estimated block lengths ranged from 31 to 90 days and were consistently longer for the bottom-water series, consistent with slower, stratification-buffered thermal persistence at depth; the 90-day search cap was reached for one series-period (SD24 bottom, current period), which we report as a conservative floor on persistence rather than a point estimate, since a 15-year window cannot reliably resolve substantially longer decorrelation times. Point estimates of PR and FAR are computed directly from the data and are unaffected by this choice; only the bootstrap CIs are. We tested for a shift of the full distribution, and not merely of its upper tail, with a two-sample Kolmogorov–Smirnov test.

### Marine-heatwave detection and pre/post-ToE attribution

We detected marine heatwaves with the hierarchical definition of Hobday *et al.*<sup>34</sup> as implemented in the `heatwaveR` R package<sup>46</sup>, identifying events as periods of at least five consecutive days on which temperature exceeds the day-of-year 90th percentile, the latter computed within an 11-day moving window from the 1986–2010 climatology. To test whether emergence coincides with a change in event risk, we split each series at its median ToE year into a pre-emergence and a post-emergence period, and we expressed the change as a risk ratio, (events~post~ / years~post~) / (events~pre~ / years~pre~), that normalises the event counts by the differing lengths of the two periods.

### Event attribution

For individual severe events we attributed the annual cumulative MHW intensity *E*~2~ (in °C-days) per series within the probabilistic event-attribution protocol of Philip *et al.*<sup>36</sup>. We estimated the secular trend in *E*~2~ with a generalised additive model containing a penalised smooth of year, *s*(year, *k* = 8), fitted by restricted maximum likelihood in `mgcv`<sup>47</sup>, and we formed the de-forced series as the 1982–2000 mean plus the GAM residuals, floored at zero because a cumulative intensity cannot be negative, thereby removing the secular trend while retaining the interannual fluctuations. The 1982–2000 window is shorter and later than the 1950–1985 primary ToE baseline and the 1950–1970 probabilistic-attribution reference period used elsewhere in this cascade; like the 150 °C-days threshold above, it was fixed in the analysis configuration rather than tuned to these results, but we note the inconsistency rather than leaving it unremarked. Because 1982–2000 already includes some of the study period's warming relative to the earlier 1950–1985/1950–1970 windows, using it as the counterfactual's additive constant is, if anything, conservative for the headline PR: a colder, more strictly pre-warming reference period would raise the factual/counterfactual contrast rather than lower it. We then computed the probability ratio and FAR for *E*~2~ exceedance across a grid of intensity thresholds from 60 to 200 °C-days in steps of 10, using a bootstrap (*n* = 5,000) with a Haldane–Anscombe continuity correction that stabilises the ratio when the counterfactual exceedance count is zero. Our headline result refers to the SD22 bottom series at *E*~2~ = 150 °C-days, the layer of greatest ecological concern because deep-water MHWs interact with the Baltic bottom-oxygen problem. Because the GAM trend defines the counterfactual, which in turn defines the headline PR, we treat its endpoint flexibility as the paper's most important robustness check: we report the fitted smooth's effective degrees of freedom (EDF), and we repeat the full de-forcing and PR calculation under three alternative trend specifications — GAMs with lower smoothing flexibility (*k* = 4 and *k* = 6), an unpenalised linear trend, and a monotone (isotonic) trend with no smoothing parameter at all — recomputing the SD22 bottom headline PR under each (Extended Data Table 8).

### Extreme value analysis and record-shattering classification

We fitted the annual maximum seasonal anomaly per (series × season) to a generalised extreme value (GEV) distribution by maximum likelihood (`extRemes::fevd`)<sup>48</sup>, and we report return levels for the 10-, 50-, 100-, 500- and 1,000-year return periods as a descriptive summary. Annual maxima are taken only from seasons with all three constituent months present, which excludes the two boundary winters produced by assigning December to the following year (the December-only final winter and the first winter lacking its December). For the record-shattering classification, however, we deliberately avoided extrapolating a 1,000-year level, because the GEV shape parameter cannot be constrained from the roughly 36 maxima of the baseline period and its maximum-likelihood estimate drifts strongly negative, imposing a spuriously low and over-confident upper bound. We therefore stabilised the tail with a Gumbel fit (shape fixed at zero) and set the record-shattering threshold at the upper 95% confidence limit of the 100-year return level, a return period that the record length can support. We further referenced the classification to the pre-warming period and applied it only to post-baseline years, so that early years cannot be flagged as records merely because the series begins there. Two classifications are computed in parallel and reported together. (i) *Baseline-stationary*: the Gumbel tail is fitted to the 1950–1985 baseline maxima, and each post-1985 year is classified as *normal* (annual maximum below the baseline 10-year return level), *elevated* (up to the baseline-period maximum), *record-breaking* (exceeds the baseline-period maximum) or *record-shattering* (exceeds the upper 95% CI of the baseline 100-year return level, following the pre-warming-reference logic of Fischer *et al.*<sup>37</sup>). (ii) *Non-stationary*: the tail is fitted to the full 1950–2024 series with a linearly time-varying location parameter (`location.fun ~ year`) and compared to the stationary fit via a likelihood-ratio test (Extended Data Table 4), and each year is classified against its own year-specific 100-year return level. We report both counts in the main text rather than treating either as a sensitivity. The two classifications are written to `outputs/tables/record_shattering_classification.csv` and `outputs/tables/record_shattering_classification_sensitivity.csv`.

We additionally report the GEV shape parameter ξ and its confidence interval for every stationary fit (Extended Data Table 10), using profile-likelihood confidence intervals where the profile-likelihood optimiser converges and the normal approximation otherwise, since the normal approximation can be unreliable for a shape parameter that is weakly constrained or close to a boundary. As a check on whether apparent season-to-season sign changes in ξ within a series reflect a genuine seasonal difference rather than small-sample noise, we additionally fitted a pooled-shape model per series: season-varying location and scale but a single shape parameter shared across all four seasons (Extended Data Table 10). We flag any return-period estimate beyond the number of annual maxima available to that fit as an extrapolation of the fitted tail rather than an interpolation within the observed record (Fig. 3d). For the non-stationary-vs-stationary comparison, AIC (= 2·nllh + 2*k*, with nllh the negative log-likelihood and *k* the number of parameters) and the likelihood-ratio statistic *D* = 2(nllh~stationary~ − nllh~non-stationary~) are computed from the same pair of fitted objects. The models are nested and differ by one parameter, so ΔAIC = 2 − *D* holds exactly and the two criteria can disagree only for 0 < *D* < 2; the pipeline asserts this identity and the equality of the reported *P*-value with the χ²~1~ tail of *D* for every fit. We additionally checked the reported optimiser convergence code for both fits and, for each combination, refitted the non-stationary model from five randomly jittered starting values (±20% of the converged solution), keeping the best log-likelihood found, to guard against the optimiser settling on a poor local optimum.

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
2. Smith, K. E. *et al.* Biological impacts of marine heatwaves. *Annu. Rev. Mar. Sci.* **15**, 119–145 (2023).
3. Wernberg, T. *et al.* Climate-driven regime shift of a temperate marine ecosystem. *Science* **353**, 169–172 (2016).
4. Cavole, L. M. *et al.* Biological impacts of the 2013–2015 warm-water anomaly in the Northeast Pacific: winners, losers, and the future. *Oceanography* **29**(2), 273–285 (2016).
5. Garrabou, J. *et al.* Marine heatwaves drive recurrent mass mortalities in the Mediterranean Sea. *Glob. Change Biol.* **28**, 5708–5725 (2022).
6. Hobday, A. J. *et al.* Categorizing and naming marine heatwaves. *Oceanography* **31**(2), 162–173 (2018).
7. Oliver, E. C. J. *et al.* Longer and more frequent marine heatwaves over the past century. *Nat. Commun.* **9**, 1324 (2018).
8. Oliver, E. C. J. *et al.* Marine heatwaves. *Annu. Rev. Mar. Sci.* **13**, 313–342 (2021).
9. Frölicher, T. L., Fischer, E. M. & Gruber, N. Marine heatwaves under global warming. *Nature* **560**, 360–364 (2018).
10. Laufkötter, C., Zscheischler, J. & Frölicher, T. L. High-impact marine heatwaves attributable to human-induced global warming. *Science* **369**, 1621–1625 (2020).
11. Holbrook, N. J. *et al.* A global assessment of marine heatwaves and their drivers. *Nat. Commun.* **10**, 2624 (2019).
12. Sen Gupta, A. *et al.* Drivers and impacts of the most extreme marine heatwave events. *Sci. Rep.* **10**, 19359 (2020).
13. Belkin, I. M. Rapid warming of large marine ecosystems. *Prog. Oceanogr.* **81**, 207–213 (2009).
14. Dutheil, C., Meier, H. E. M., Gröger, M. & Börgel, F. Understanding past and future sea surface temperature trends in the Baltic Sea. *Clim. Dyn.* **58**, 3021–3039 (2022).
15. Stockmayer, V. & Lehmann, A. Variations of temperature, salinity and oxygen of the Baltic Sea for the period 1950 to 2020. *Oceanologia* **65**, 466–483 (2023).
16. HELCOM/Baltic Earth. *Climate Change in the Baltic Sea — 2021 Fact Sheet*. Baltic Sea Environment Proceedings No. 180 (HELCOM/Baltic Earth, 2021).
17. Meier, H. E. M. *et al.* Climate change in the Baltic Sea region: a summary. *Earth Syst. Dyn.* **13**, 457–593 (2022).
18. Reusch, T. B. H. *et al.* The Baltic Sea as a time machine for the future coastal ocean. *Sci. Adv.* **4**, eaar8195 (2018).
19. Viitasalo, M. & Bonsdorff, E. Global climate change and the Baltic Sea ecosystem: direct and indirect effects on species, communities and ecosystem functioning. *Earth Syst. Dyn.* **13**, 711–747 (2022).
20. Hinrichs, I. *et al.* The Baltic and North Seas Climatology (BNSC) — a comprehensive, observation-based data product of atmospheric and hydrographic parameters. *Front. Earth Sci.* **7**, 158 (2019).
21. Börgel, F., Frauen, C., Neumann, T., Schimanke, S. & Meier, H. E. M. Impact of the Atlantic Multidecadal Oscillation on Baltic Sea variability. *Geophys. Res. Lett.* **45**, 9880–9888 (2018).
22. Voss, R. *et al.* Ecological–economic sustainability of the Baltic cod fisheries under ocean warming and acidification. *J. Environ. Manage.* **238**, 110–120 (2019).
23. Dabulevičienė, T. & Servaitė, I. Characteristics of marine heatwaves in the southeastern Baltic Sea based on long-term in situ and satellite observations. *J. Mar. Sci. Eng.* (2024).
24. Lindenthal, A. *et al.* Baltic Sea surface temperature analysis 2022: a study of marine heatwaves and overall high seasonal temperatures. *State Planet* **4-osr8**, 16 (2024); preprint at <https://doi.org/10.5194/sp-2023-23> (2023).
25. Gröger, M., Dutheil, C., Börgel, F. & Meier, H. E. M. Drivers of marine heatwaves in a stratified marginal sea. *Clim. Dyn.* **62**, 3231–3243 (2024).
26. Hawkins, E. & Sutton, R. Time of emergence of climate signals. *Geophys. Res. Lett.* **39**, L01702 (2012).
27. Killick, R. & Eckley, I. A. changepoint: an R package for changepoint analysis. *J. Stat. Softw.* **58**(3), 1–19 (2014).
28. Bai, J. & Perron, P. Computation and analysis of multiple structural change models. *J. Appl. Econom.* **18**, 1–22 (2003).
29. Möllmann, C., Diekmann, R., Müller-Karulis, B., Kornilovs, G., Plikshs, M. & Axe, P. Reorganization of a large marine ecosystem due to atmospheric and anthropogenic pressure: a discontinuous regime shift in the Central Baltic Sea. *Glob. Change Biol.* **15**, 1377–1393 (2009).
30. Helske, J. KFAS: exponential family state space models in R. *J. Stat. Softw.* **78**, 1–39 (2017).
31. Bindoff, N. L. *et al.* Detection and attribution of climate change: from global to regional. In *Climate Change 2013: The Physical Science Basis. Contribution of Working Group I to the Fifth Assessment Report of the IPCC* (eds Stocker, T. F. *et al.*) 867–952 (Cambridge Univ. Press, 2013).
32. Otto, F. E. L. Attribution of weather and climate events. *Annu. Rev. Environ. Resour.* **42**, 627–646 (2017).
33. Stott, P. A., Stone, D. A. & Allen, M. R. Human contribution to the European heatwave of 2003. *Nature* **432**, 610–614 (2004).
34. Hobday, A. J. *et al.* A hierarchical approach to defining marine heatwaves. *Prog. Oceanogr.* **141**, 227–238 (2016).
35. Shepherd, T. G. *et al.* Storylines: an alternative approach to representing uncertainty in physical aspects of climate change. *Clim. Change* **151**, 555–571 (2018).
36. Philip, S. Y. *et al.* A protocol for probabilistic extreme event attribution analyses. *Adv. Stat. Climatol. Meteorol. Oceanogr.* **6**, 177–203 (2020).
37. Fischer, E. M., Sippel, S. & Knutti, R. Increasing probability of record-shattering climate extremes. *Nat. Clim. Change* **11**, 689–695 (2021).
38. Carstensen, J., Andersen, J. H., Gustafsson, B. G. & Conley, D. J. Deoxygenation of the Baltic Sea during the last century. *Proc. Natl Acad. Sci. USA* **111**, 5628–5633 (2014).
39. Liblik, T. & Lips, U. Stratification has strengthened in the Baltic Sea — an analysis of 35 years of observational data. *Front. Earth Sci.* **7**, 174 (2019).
40. Meier, H. E. M. *et al.* Oceanographic regional climate projections for the Baltic Sea until 2100. *Earth Syst. Dyn.* **13**, 159–199 (2022).
41. Gröger, M., Arneborg, L., Dieterich, C., Höglund, A. & Meier, H. E. M. Summer hydrographic changes in the Baltic Sea, Kattegat and Skagerrak projected in an ensemble of climate scenarios downscaled with a coupled regional ocean–sea ice–atmosphere model. *Clim. Dyn.* **53**, 5945–5966 (2019).
42. Cleveland, W. S. Robust locally weighted regression and smoothing scatterplots. *J. Am. Stat. Assoc.* **74**, 829–836 (1979).
43. Hegerl, G. C. *et al.* Multi-fingerprint detection and attribution analysis of greenhouse gas, greenhouse gas-plus-aerosol and solar forced climate change. *Clim. Dyn.* **13**, 613–634 (1997).
44. Allen, M. R. & Stott, P. A. Estimating signal amplitudes in optimal fingerprinting, part I: theory. *Clim. Dyn.* **21**, 477–491 (2003).
45. Ribes, A., Planton, S. & Terray, L. Application of regularised optimal fingerprinting to attribution. Part I: method, properties and idealised analysis. *Clim. Dyn.* **41**, 2817–2836 (2013).
46. Schlegel, R. W. & Smit, A. J. heatwaveR: a central algorithm for the detection of heatwaves and cold-spells. *J. Open Source Softw.* **3**, 821 (2018).
47. Wood, S. N. Fast stable restricted maximum likelihood and marginal likelihood estimation of semiparametric generalized linear models. *J. R. Stat. Soc. B* **73**, 3–36 (2011).
48. Coles, S. *An Introduction to Statistical Modeling of Extreme Values* (Springer, 2001).
49. Lehmann, A. *et al.* The Baltic Sea Oscillation. *Boreal Environ. Res.* (2002). [full author list, volume and pages to be confirmed before submission]
50. Wild, M. Global dimming and brightening. *Science* (2012). [volume and pages to be confirmed before submission]
51. Ting, M., Kushnir, Y., Seager, R. & Li, C. Forced and internal twentieth-century SST trends in the North Atlantic. *J. Clim.* **22**, 1469–1481 (2009).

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

Median ToE year, event counts pre/post, risk ratio, FAR, and duration change (%), mean and median. Duration is right-skewed, so the median is the more robust summary; `duration_iqr_*` gives the interquartile range for each period.

| series_id | toe_year | n_events_pre | n_events_post | risk_ratio | far | mean_duration_pre | mean_duration_post | duration_change_pct | median_duration_pre | median_duration_post | median_duration_change_pct | duration_iqr_pre | duration_iqr_post |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| sd22_surface | 2015 | 76 | 43 | 3.73 | 0.73 | 14.36 | 17.56 | 22.31 |  9 | 12.00 | 33.33 | 10 | 17.00 |
| sd22_bottom | 2006 | 49 | 53 | 3.24 | 0.69 | 15.61 | 42.81 | 174.22 | 11 | 20.00 | 81.82 |  9 | 41.00 |
| sd24_surface | 2016 | 62 | 36 | 4.32 | 0.77 | 17.95 | 23.69 | 31.99 | 12 | 15.50 | 29.17 | 15 | 14.75 |
| sd24_bottom | 2016 | 61 | 28 | 3.42 | 0.71 | 22.66 | 48.54 | 114.23 | 12 | 38.50 | 220.83 | 14 | 57.75 |

### Extended Data Table 3 | Event attribution at *E*~2~ = 150 °C-days per series

Factual exceedance count, counterfactual count, PR, FAR (with 95% bootstrap CIs).

| series_id | n | x_factual | x_counterfactual | pr | pr_ci_lower | pr_ci_upper | far | far_ci_lower | far_ci_upper |
|---|---|---|---|---|---|---|---|---|---|
| sd22_surface | 11 | 7 | 3 | 2.14 | 1.18 | 9.00 | 0.53 | 0.15 | 0.89 |
| sd22_bottom | 11 | 7 | 0 | 15.00 | 9.00 | 21.00 | 0.93 | 0.89 | 0.95 |
| sd24_surface | 10 | 8 | 2 | 3.40 | 1.67 | 17.00 | 0.71 | 0.40 | 0.94 |
| sd24_bottom | 11 | 6 | 3 | 1.86 | 1.00 | 7.00 | 0.46 | 0.00 | 0.86 |

### Extended Data Table 4 | Non-stationary GEV fit per (series × season)

Location-parameter slope μ₁ (°C yr⁻¹), negative log-likelihood of the stationary (`nllh_stationary`, 3 parameters) and non-stationary (`nllh_ns`, 4 parameters) fits, likelihood-ratio statistic `lrt_stat` (*D* = 2(nllh_stationary − nllh_ns)) and its *P*-value (χ²~1~, `p_lrt_text`), AIC for both models and `delta_aic` (AIC~ns~ − AIC~stationary~; negative favours the non-stationary model). All quantities come from the same two fitted objects, so `delta_aic` = 2 − *D* exactly. Fits that did not converge: 0 of 32 (optimiser convergence code ≠ 0). `n_restarts_improved` is how many of 5 refits from jittered starting values found a better log-likelihood than the original fit, checking whether the reported non-stationary fit could be an artefact of the optimiser settling on a poor local optimum (Methods).

| series_id | season | mu_slope | nllh_stationary | nllh_ns | lrt_stat | p_lrt_text | aic_stationary | aic_ns | delta_aic | n_restarts_improved |
|---|---|---|---|---|---|---|---|---|---|---|
| sd22_surface | DJF | 0.035 | 115.441 | 96.895 | 37.090 | <0.001 | 236.881 | 201.791 | -35.090 | 0 |
| sd22_bottom | DJF | 0.020 | 72.005 | 53.584 | 36.842 | <0.001 | 150.010 | 115.169 | -34.842 | 0 |
| sd24_surface | DJF | 0.029 | 103.262 | 86.346 | 33.832 | <0.001 | 212.523 | 180.691 | -31.832 | 0 |
| sd24_bottom | DJF | 0.026 | 91.292 | 72.458 | 37.669 | <0.001 | 188.585 | 152.916 | -35.669 | 2 |
| sd22_surface | MAM | 0.043 | 130.838 | 109.280 | 43.116 | <0.001 | 267.675 | 226.559 | -41.116 | 1 |
| sd22_bottom | MAM | 0.015 | 68.884 | 55.630 | 26.509 | <0.001 | 143.768 | 119.259 | -24.509 | 2 |
| sd24_surface | MAM | 0.042 | 134.568 | 114.236 | 40.663 | <0.001 | 275.136 | 236.473 | -38.663 | 1 |
| sd24_bottom | MAM | 0.026 | 100.474 | 83.328 | 34.293 | <0.001 | 206.948 | 174.656 | -32.293 | 2 |
| sd22_surface | JJA | 0.018 | 124.216 | 120.162 | 8.107 | 0.004 | 254.432 | 248.325 | -6.107 | 1 |
| sd22_bottom | JJA | 0.017 | 64.789 | 49.805 | 29.967 | <0.001 | 135.577 | 107.610 | -27.967 | 0 |
| sd24_surface | JJA | 0.025 | 125.480 | 118.277 | 14.406 | <0.001 | 256.960 | 244.554 | -12.406 | 3 |
| sd24_bottom | JJA | 0.015 | 94.139 | 86.989 | 14.302 | <0.001 | 194.279 | 181.977 | -12.302 | 2 |
| sd22_surface | SON | 0.026 | 106.794 | 93.693 | 26.203 | <0.001 | 219.589 | 195.386 | -24.203 | 0 |
| sd22_bottom | SON | 0.017 | 72.136 | 58.816 | 26.640 | <0.001 | 150.271 | 125.631 | -24.640 | 1 |
| sd24_surface | SON | 0.020 | 106.627 | 98.612 | 16.029 | <0.001 | 219.253 | 205.224 | -14.029 | 0 |
| sd24_bottom | SON | 0.015 | 84.664 | 76.849 | 15.628 | <0.001 | 175.327 | 161.699 | -13.628 | 3 |

### Extended Data Table 5 | Record-shattering events under the co-headline non-stationary GEV classification

Record-shattering events under the non-stationary classification (full-series Gumbel fit, time-varying location parameter, year-specific 100-year return level), each listed with its annual maximum anomaly and the year-specific threshold it exceeded; compare with the baseline-stationary classification reported in Fig. 5d. Total non-stationary record-shattering events: 4.

| series_id | season | season_year | annual_max_anom | rl_rs |
|---|---|---|---|---|
| sd22_bottom | SON | 2023 | 3.49 | 3.46 |
| sd22_bottom | SON | 2024 | 3.47 | 3.47 |
| sd22_surface | MAM | 1990 | 6.63 | 6.08 |
| sd24_surface | MAM | 1990 | 6.67 | 6.14 |

### Extended Data Table 6 | Baseline-noise σ per series and season, across baseline windows

σ of the detrended LOWESS residuals within each candidate baseline window (Methods, "Time of Emergence"). The final column (1986–2010) is not used as a ToE reference; it is included here only to show how σ itself changes when the window shifts into the already-warmed period (compare with Extended Data Table 7).

| series_id | season | 1950-1980 (conservative, 31 yr) | 1950-1985 (primary, 36 yr) | 1956-1985 (30 yr) | 1966-1985 (20 yr) | 1961-1990 (WMO) | 1986-2010 (recent, not a ToE reference) |
|---|---|---|---|---|---|---|---|
| sd22_surface | DJF | 0.63 | 0.67 | 0.69 | 0.77 | 0.74 | 0.92 |
| sd22_surface | JJA | 0.73 | 0.73 | 0.76 | 0.61 | 0.72 | 0.94 |
| sd22_surface | MAM | 0.69 | 0.67 | 0.69 | 0.63 | 0.74 | 0.89 |
| sd22_surface | SON | 0.55 | 0.52 | 0.45 | 0.38 | 0.38 | 0.61 |
| sd22_bottom | DJF | 0.40 | 0.39 | 0.40 | 0.45 | 0.40 | 0.33 |
| sd22_bottom | JJA | 0.35 | 0.34 | 0.34 | 0.33 | 0.32 | 0.30 |
| sd22_bottom | MAM | 0.45 | 0.47 | 0.47 | 0.44 | 0.41 | 0.41 |
| sd22_bottom | SON | 0.36 | 0.35 | 0.34 | 0.36 | 0.35 | 0.36 |
| sd24_surface | DJF | 0.58 | 0.63 | 0.62 | 0.69 | 0.65 | 0.75 |
| sd24_surface | JJA | 0.75 | 0.75 | 0.80 | 0.66 | 0.79 | 1.02 |
| sd24_surface | MAM | 0.62 | 0.63 | 0.66 | 0.66 | 0.82 | 1.01 |
| sd24_surface | SON | 0.63 | 0.60 | 0.54 | 0.43 | 0.44 | 0.54 |
| sd24_bottom | DJF | 0.54 | 0.55 | 0.53 | 0.57 | 0.55 | 0.54 |
| sd24_bottom | JJA | 0.59 | 0.64 | 0.70 | 0.63 | 0.70 | 0.75 |
| sd24_bottom | MAM | 0.51 | 0.52 | 0.56 | 0.54 | 0.65 | 0.71 |
| sd24_bottom | SON | 0.66 | 0.64 | 0.68 | 0.48 | 0.43 | 0.53 |

### Extended Data Table 7 | Shifting-baseline diagnostic: the 1986–2010 window versus the 1950–1985 primary baseline

Per series and season, the reference level (mean) and noise amplitude (σ) of the 1986–2010 window compared with the 1950–1985 primary baseline. `mean_shift` is the recent-window mean minus the primary-window mean (°C); `sd_ratio_recent_over_primary` is the ratio of the two σ values. This quantifies how far the reference frame itself has moved, independent of any ToE calculation, and is the basis for excluding 1986–2010 as a ToE reference baseline (Methods).

| series_id | season | primary_mean | recent_mean | mean_shift | primary_sd | recent_sd | sd_ratio_recent_over_primary |
|---|---|---|---|---|---|---|---|
| sd22_surface | DJF | 1.97 | 2.94 | 0.97 | 0.67 | 0.92 | 1.38 |
| sd22_surface | JJA | 17.20 | 17.74 | 0.53 | 0.73 | 0.94 | 1.30 |
| sd22_surface | MAM | 5.46 | 6.64 | 1.17 | 0.67 | 0.89 | 1.33 |
| sd22_surface | SON | 11.44 | 11.78 | 0.34 | 0.52 | 0.61 | 1.17 |
| sd22_bottom | DJF | 4.69 | 5.28 | 0.58 | 0.39 | 0.33 | 0.84 |
| sd22_bottom | JJA | 9.57 | 10.00 | 0.43 | 0.34 | 0.30 | 0.90 |
| sd22_bottom | MAM | 5.42 | 5.95 | 0.53 | 0.47 | 0.41 | 0.87 |
| sd22_bottom | SON | 8.29 | 8.56 | 0.27 | 0.35 | 0.36 | 1.02 |
| sd24_surface | DJF | 2.87 | 3.66 | 0.79 | 0.63 | 0.75 | 1.20 |
| sd24_surface | JJA | 16.63 | 17.31 | 0.68 | 0.75 | 1.02 | 1.36 |
| sd24_surface | MAM | 4.55 | 5.71 | 1.15 | 0.63 | 1.01 | 1.60 |
| sd24_surface | SON | 12.05 | 12.27 | 0.23 | 0.60 | 0.54 | 0.90 |
| sd24_bottom | DJF | 3.87 | 4.61 | 0.74 | 0.55 | 0.54 | 0.98 |
| sd24_bottom | JJA | 9.95 | 10.39 | 0.44 | 0.64 | 0.75 | 1.17 |
| sd24_bottom | MAM | 3.54 | 4.40 | 0.87 | 0.52 | 0.71 | 1.38 |
| sd24_bottom | SON | 10.78 | 10.86 | 0.08 | 0.64 | 0.53 | 0.82 |

### Extended Data Table 8 | GAM endpoint-flexibility sensitivity for the event-scale attribution headline

Probability ratio (PR) for *E*~2~ ≥ 150 °C-days exceedance in the 2014–2024 factual period, per series, recomputed under four alternative trend specifications for the counterfactual-forming smooth: the headline GAM (`k` = 8), two lower-flexibility GAMs (`k` = 4, `k` = 6), an unpenalised linear trend, and a monotone (isotonic) trend. `edf` is the fitted trend's effective degrees of freedom (2 for the linear fit; the number of distinct monotone steps for the isotonic fit). This is the paper's central robustness check (Methods, "Event-scale attribution") — the counterfactual, and hence the headline PR, is only as good as the trend specification that defines it.

| series_id | method | edf | pr | pr_ci_lower | pr_ci_upper | far |
|---|---|---|---|---|---|---|
| sd22_surface | gam_k4 | 1.58 | 2.14 | 1.18 | 9.00 | 0.53 |
| sd22_surface | gam_k6 | 1.57 | 2.14 | 1.18 | 9.00 | 0.53 |
| sd22_surface | gam_k8 | 1.57 | 2.14 | 1.18 | 9.00 | 0.53 |
| sd22_surface | linear | 1.00 | 2.14 | 1.18 | 9.00 | 0.53 |
| sd22_surface | monotone | 8.00 | 3.00 | 1.44 | 15.05 | 0.67 |
| sd22_bottom | gam_k4 | 2.88 | 15.00 | 9.00 | 21.00 | 0.93 |
| sd22_bottom | gam_k6 | 4.58 | 15.00 | 9.00 | 21.00 | 0.93 |
| sd22_bottom | gam_k8 | 5.72 | 15.00 | 9.00 | 21.00 | 0.93 |
| sd22_bottom | linear | 1.00 | 1.36 | 1.00 | 2.60 | 0.27 |
| sd22_bottom | monotone | 9.00 | 15.00 | 9.00 | 21.00 | 0.93 |
| sd24_surface | gam_k4 | 1.81 | 3.40 | 1.67 | 17.00 | 0.71 |
| sd24_surface | gam_k6 | 1.83 | 3.40 | 1.67 | 17.00 | 0.71 |
| sd24_surface | gam_k8 | 1.84 | 3.40 | 1.67 | 17.00 | 0.71 |
| sd24_surface | linear | 1.00 | 3.40 | 1.67 | 17.00 | 0.71 |
| sd24_surface | monotone | 7.00 | 5.67 | 2.33 | 21.00 | 0.82 |
| sd24_bottom | gam_k4 | 1.90 | 1.86 | 1.00 | 7.00 | 0.46 |
| sd24_bottom | gam_k6 | 2.03 | 1.86 | 1.00 | 7.00 | 0.46 |
| sd24_bottom | gam_k8 | 2.04 | 1.86 | 1.00 | 7.00 | 0.46 |
| sd24_bottom | linear | 1.00 | 1.44 | 1.00 | 3.00 | 0.31 |
| sd24_bottom | monotone | 6.00 | 2.60 | 1.29 | 13.00 | 0.62 |

### Extended Data Table 9 | Block-bootstrap decorrelation lengths for the probabilistic (Stott-framework) attribution

Per series, the probability ratio and 90% block-bootstrap confidence interval for exceedance of the 90th percentile of the 1950–1970 reference distribution (Fig. 3a), alongside the estimated decorrelation block length (days) used to build that bootstrap for the reference and current periods respectively (Methods, "Marine-heatwave risk shift"). Point estimates are identical to an independent-days bootstrap; only the CI width depends on this choice.

| series_id | threshold | pr | pr_ci_lower | pr_ci_upper | far | block_length_ref | block_length_cur |
|---|---|---|---|---|---|---|---|
| sd22_surface | 17.87 | 1.69 | 1.25 | 2.20 | 0.41 | 32 | 31 |
| sd22_bottom | 10.17 | 2.20 | 1.55 | 3.00 | 0.55 | 44 | 89 |
| sd24_surface | 17.66 | 1.77 | 1.30 | 2.41 | 0.43 | 39 | 41 |
| sd24_bottom | 11.90 | 1.81 | 1.20 | 2.58 | 0.45 | 70 | 90 |

### Extended Data Table 10 | GEV shape parameter (ξ) stability per series and season

Per (series × season): the stationary-fit shape parameter ξ with its confidence interval and the method used to obtain it (profile likelihood where the optimiser converges, otherwise the normal approximation); the number of annual maxima the fit used; and, per series, the pooled-shape fit's single shared ξ across all four seasons for comparison against the four per-season values (Methods, "Extreme value analysis and record-shattering classification"). `n_maxima` also sets the extrapolation flag underlying Fig. 3d (Methods): any return period beyond `n_maxima` is an extrapolation of the fitted tail rather than an interpolation within the observed record.

| series_id | season | shape | shape_ci_lower | shape_ci_upper | shape_ci_method | n_maxima |
|---|---|---|---|---|---|---|
| sd22_surface | DJF | -0.316 | -0.361 | -0.169 | proflik | 74 |
| sd22_bottom | DJF | -0.096 | -0.117 | 0.076 | proflik | 74 |
| sd24_surface | DJF | -0.190 | -0.287 | 0.005 | proflik | 74 |
| sd24_bottom | DJF | -0.165 | -0.097 | -0.097 | proflik | 74 |
| sd22_surface | MAM | -0.156 | -0.217 | -0.012 | proflik | 75 |
| sd22_bottom | MAM | -0.255 | -0.376 | -0.021 | proflik | 75 |
| sd24_surface | MAM | -0.095 | -0.215 | 0.031 | proflik | 75 |
| sd24_bottom | MAM | -0.253 | -0.350 | -0.037 | proflik | 75 |
| sd22_surface | JJA | -0.200 | -0.286 | -0.013 | proflik | 75 |
| sd22_bottom | JJA | 0.023 | -0.160 | 0.300 | proflik | 75 |
| sd24_surface | JJA | -0.181 | -0.253 | -0.017 | proflik | 75 |
| sd24_bottom | JJA | -0.389 | -0.460 | -0.215 | proflik | 75 |
| sd22_surface | SON | -0.182 | -0.272 | -0.010 | proflik | 75 |
| sd22_bottom | SON | 0.050 | 0.011 | 0.185 | proflik | 75 |
| sd24_surface | SON | -0.120 | -0.140 | -0.140 | proflik | 75 |
| sd24_bottom | SON | -0.144 | -0.058 | -0.058 | proflik | 75 |

| series_id | season | per_season_shape | pooled_shape | per_season_return_level | pooled_return_level |
|---|---|---|---|---|---|
| sd22_surface | DJF | -0.316 | -0.202 | 4.565 | 4.992 |
| sd22_surface | MAM | -0.156 | -0.202 | 6.094 | 5.909 |
| sd22_surface | JJA | -0.200 | -0.202 | 6.060 | 6.050 |
| sd22_surface | SON | -0.182 | -0.202 | 4.508 | 4.440 |
| sd22_bottom | DJF | -0.096 | -0.039 | 2.998 | 3.217 |
| sd22_bottom | MAM | -0.255 | -0.039 | 2.262 | 2.913 |
| sd22_bottom | JJA | 0.023 | -0.039 | 3.124 | 2.894 |
| sd22_bottom | SON | 0.050 | -0.039 | 3.427 | 3.042 |
| sd24_surface | DJF | -0.190 | -0.143 | 3.964 | 4.152 |
| sd24_surface | MAM | -0.095 | -0.143 | 6.455 | 6.153 |
| sd24_surface | JJA | -0.181 | -0.143 | 6.314 | 6.517 |
| sd24_surface | SON | -0.120 | -0.143 | 4.476 | 4.375 |
| sd24_bottom | DJF | -0.165 | -0.218 | 3.362 | 3.219 |
| sd24_bottom | MAM | -0.253 | -0.218 | 3.254 | 3.352 |
| sd24_bottom | JJA | -0.389 | -0.218 | 2.980 | 3.389 |
| sd24_bottom | SON | -0.144 | -0.218 | 2.994 | 2.817 |

### Extended Data Table 11 | Counterfactual γ-handling sensitivity: attributable MHW days per series, post-2010

Total attributable MHW days (2010–2024) per series under three counterfactual constructions: `seasonal_gamma_headline` (this paper's headline - season-specific γ), `median_gamma_sensitivity` (the original series-wide median-γ construction), and `detected_only_sensitivity` (season-specific γ, but zeroing undetected series-season-driver combinations). Methods, "Detection and attribution of external drivers."

| series_id | seasonal_gamma_headline | median_gamma_sensitivity | detected_only_sensitivity |
|---|---|---|---|
| sd22_bottom | 494 | 573 | 469 |
| sd22_surface | 505 | 552 | 416 |
| sd24_bottom | 694 | 723 | 600 |
| sd24_surface | 556 | 557 | 505 |

### Extended Data Table 12 | Fixed-lag sensitivity for the seasonal DLM (NAO, AMO)

Per (series × season), the RMSE-searched headline lag and γ (from Extended Data Table 1's underlying data) alongside a fixed, physically motivated lag (NAO 1 year, AMO 3 years) and its γ. Methods, "Detection and attribution of external drivers."

| series_id | season | driver | fixed_lag | gamma | ci_lower | ci_upper | detected |
|---|---|---|---|---|---|---|---|
| sd22_surface | DJF | NAO | 1 | 0.306 | 0.047 | 0.564 | TRUE |
| sd22_bottom | DJF | NAO | 1 | 0.120 | -0.004 | 0.244 | FALSE |
| sd24_surface | DJF | NAO | 1 | 0.319 | 0.104 | 0.534 | TRUE |
| sd24_bottom | DJF | NAO | 1 | 0.199 | 0.019 | 0.378 | TRUE |
| sd22_surface | MAM | NAO | 1 | 0.193 | -0.123 | 0.509 | FALSE |
| sd22_bottom | MAM | NAO | 1 | 0.023 | -0.158 | 0.204 | FALSE |
| sd24_surface | MAM | NAO | 1 | 0.286 | -0.038 | 0.610 | FALSE |
| sd24_bottom | MAM | NAO | 1 | 0.184 | -0.063 | 0.431 | FALSE |
| sd22_surface | JJA | NAO | 1 | -0.133 | -0.376 | 0.109 | FALSE |
| sd22_bottom | JJA | NAO | 1 | -0.106 | -0.208 | -0.004 | FALSE |
| sd24_surface | JJA | NAO | 1 | -0.143 | -0.405 | 0.118 | FALSE |
| sd24_bottom | JJA | NAO | 1 | 0.042 | -0.196 | 0.281 | FALSE |
| sd22_surface | SON | NAO | 1 | -0.115 | -0.290 | 0.060 | FALSE |
| sd22_bottom | SON | NAO | 1 | 0.023 | -0.098 | 0.144 | FALSE |
| sd24_surface | SON | NAO | 1 | -0.123 | -0.305 | 0.060 | FALSE |
| sd24_bottom | SON | NAO | 1 | -0.034 | -0.232 | 0.164 | FALSE |
| sd22_surface | DJF | AMO | 3 | 0.214 | -1.259 | 1.688 | FALSE |
| sd22_bottom | DJF | AMO | 3 | 0.382 | -0.325 | 1.090 | FALSE |
| sd24_surface | DJF | AMO | 3 | 0.393 | -0.840 | 1.626 | FALSE |
| sd24_bottom | DJF | AMO | 3 | 0.531 | -0.469 | 1.531 | FALSE |
| sd22_surface | MAM | AMO | 3 | -0.120 | -1.302 | 1.062 | FALSE |
| sd22_bottom | MAM | AMO | 3 | 0.237 | -0.401 | 0.875 | FALSE |
| sd24_surface | MAM | AMO | 3 | -0.157 | -1.414 | 1.100 | FALSE |
| sd24_bottom | MAM | AMO | 3 | 0.215 | -0.819 | 1.249 | FALSE |
| sd22_surface | JJA | AMO | 3 | 0.086 | -0.836 | 1.008 | FALSE |
| sd22_bottom | JJA | AMO | 3 | 0.251 | -0.210 | 0.712 | FALSE |
| sd24_surface | JJA | AMO | 3 | 0.150 | -0.877 | 1.177 | FALSE |
| sd24_bottom | JJA | AMO | 3 | 0.649 | -0.324 | 1.621 | FALSE |
| sd22_surface | SON | AMO | 3 | -0.123 | -0.907 | 0.662 | FALSE |
| sd22_bottom | SON | AMO | 3 | 0.000 | -0.647 | 0.648 | FALSE |
| sd24_surface | SON | AMO | 3 | 0.000 | -0.800 | 0.801 | FALSE |
| sd24_bottom | SON | AMO | 3 | -0.077 | -0.969 | 0.815 | FALSE |

### Extended Data Table 13 | DLM identifiability sensitivity: Q/H ratio, no-level refit, and fixed Q/H grid

Per (series × driver), annual-series fit: `q_level`/`h_obs` are the maximum-likelihood level and observation variances and their ratio; `gamma_headline` is the standard annual-series fit, not the seasonal headline γ of Extended Data Table 1 (the two can differ in sign, notably for AMO); `gamma_no_level` refits with no random-walk level at all. The second table sweeps a fixed Q/H ratio (rather than the ML estimate) across five orders of magnitude and reports γ at each. Methods, "Detection and attribution of external drivers."

| series_id | driver | gamma_headline | q_level | h_obs | q_over_h_ml | gamma_no_level |
|---|---|---|---|---|---|---|
| sd22_surface | GMST | 1.615 | 0.000 | 0.278 | 0.000 | 1.615 |
| sd22_bottom | GMST | 0.170 | 0.023 | 0.069 | 0.335 | 1.106 |
| sd24_surface | GMST | 0.922 | 0.049 | 0.205 | 0.241 | 1.610 |
| sd24_bottom | GMST | 0.785 | 0.063 | 0.186 | 0.339 | 1.245 |
| sd22_surface | NAO | 0.566 | 0.044 | 0.158 | 0.276 | 0.745 |
| sd22_bottom | NAO | 0.048 | 0.024 | 0.069 | 0.344 | 0.190 |
| sd24_surface | NAO | 0.561 | 0.044 | 0.181 | 0.241 | 0.734 |
| sd24_bottom | NAO | 0.434 | 0.046 | 0.191 | 0.239 | 0.623 |
| sd22_surface | AMO | -0.560 | 0.066 | 0.173 | 0.381 | 1.213 |
| sd22_bottom | AMO | -0.389 | 0.025 | 0.067 | 0.367 | 0.953 |
| sd24_surface | AMO | -0.532 | 0.076 | 0.183 | 0.415 | 1.261 |
| sd24_bottom | AMO | -0.984 | 0.063 | 0.184 | 0.345 | 0.590 |

| series_id | driver | q_over_h_fixed | gamma_fixed_qr |
|---|---|---|---|
| sd22_surface | GMST | 0.010 | 1.422 |
| sd22_surface | GMST | 0.100 | 1.018 |
| sd22_surface | GMST | 1.000 | 0.764 |
| sd22_surface | GMST | 10.000 | 0.769 |
| sd22_surface | GMST | 100.000 | 0.802 |
| sd22_bottom | GMST | 0.010 | 0.958 |
| sd22_bottom | GMST | 0.100 | 0.409 |
| sd22_bottom | GMST | 1.000 | 0.067 |
| sd22_bottom | GMST | 10.000 | 0.033 |
| sd22_bottom | GMST | 100.000 | 0.040 |
| sd24_surface | GMST | 0.010 | 1.450 |
| sd24_surface | GMST | 0.100 | 1.042 |
| sd24_surface | GMST | 1.000 | 0.831 |
| sd24_surface | GMST | 10.000 | 0.906 |
| sd24_surface | GMST | 100.000 | 0.963 |
| sd24_bottom | GMST | 0.010 | 1.167 |
| sd24_bottom | GMST | 0.100 | 0.879 |
| sd24_bottom | GMST | 1.000 | 0.788 |
| sd24_bottom | GMST | 10.000 | 0.926 |
| sd24_bottom | GMST | 100.000 | 0.985 |
| sd22_surface | NAO | 0.010 | 0.607 |
| sd22_surface | NAO | 0.100 | 0.594 |
| sd22_surface | NAO | 1.000 | 0.518 |
| sd22_surface | NAO | 10.000 | 0.467 |
| sd22_surface | NAO | 100.000 | 0.458 |
| sd22_bottom | NAO | 0.010 | 0.092 |
| sd22_bottom | NAO | 0.100 | 0.068 |
| sd22_bottom | NAO | 1.000 | 0.033 |
| sd22_bottom | NAO | 10.000 | 0.025 |
| sd22_bottom | NAO | 100.000 | 0.026 |
| sd24_surface | NAO | 0.010 | 0.611 |
| sd24_surface | NAO | 0.100 | 0.592 |
| sd24_surface | NAO | 1.000 | 0.496 |
| sd24_surface | NAO | 10.000 | 0.434 |
| sd24_surface | NAO | 100.000 | 0.423 |
| sd24_bottom | NAO | 0.010 | 0.517 |
| sd24_bottom | NAO | 0.100 | 0.472 |
| sd24_bottom | NAO | 1.000 | 0.368 |
| sd24_bottom | NAO | 10.000 | 0.328 |
| sd24_bottom | NAO | 100.000 | 0.326 |
| sd22_surface | AMO | 0.010 | 0.132 |
| sd22_surface | AMO | 0.100 | -0.459 |
| sd22_surface | AMO | 1.000 | -0.588 |
| sd22_surface | AMO | 10.000 | -0.607 |
| sd22_surface | AMO | 100.000 | -0.607 |
| sd22_bottom | AMO | 0.010 | 0.189 |
| sd22_bottom | AMO | 0.100 | -0.297 |
| sd22_bottom | AMO | 1.000 | -0.402 |
| sd22_bottom | AMO | 10.000 | -0.396 |
| sd22_bottom | AMO | 100.000 | -0.395 |
| sd24_surface | AMO | 0.010 | 0.146 |
| sd24_surface | AMO | 0.100 | -0.467 |
| sd24_surface | AMO | 1.000 | -0.526 |
| sd24_surface | AMO | 10.000 | -0.488 |
| sd24_surface | AMO | 100.000 | -0.474 |
| sd24_bottom | AMO | 0.010 | -0.389 |
| sd24_bottom | AMO | 0.100 | -0.951 |
| sd24_bottom | AMO | 1.000 | -0.946 |
| sd24_bottom | AMO | 10.000 | -0.898 |
| sd24_bottom | AMO | 100.000 | -0.901 |
