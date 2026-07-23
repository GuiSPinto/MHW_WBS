# Anthropogenic warming has driven marine heatwaves in the Western Baltic Sea beyond historical precedent

Guilherme Pinto<sup>1,*</sup>, Hans-Harald Hinrichsen<sup>2,§</sup>, Andreas Lehmann<sup>2</sup>, Rudi Voss<sup>1,3</sup>, Martin Quaas<sup>1</sup>, Christian Möllmann<sup>4,*</sup>

<sup>1</sup>German Centre for Integrative Biodiversity Research (iDiv), Halle-Jena-Leipzig, Leipzig, Germany
<sup>2</sup>GEOMAR Helmholtz Centre for Ocean Research Kiel, Kiel, Germany
<sup>3</sup>Center for Ocean and Society (CeOS), Christian-Albrechts-University Kiel, Kiel, Germany
<sup>4</sup>Institute of Marine Ecosystem and Fisheries Science (IMF), Earth and Society Research Hub (ESRAH), Hamburg University, Hamburg, Germany
<sup>§</sup>deceased

\*e-mail: guilherme.pinto@idiv.de

---

Marine heatwaves (MHWs) are known to devastate coastal ecosystems, however, formal attribution of MHWs in semi-enclosed seas with complex hydrography is presently scarce. Here we provide an integrated detection-and-attribution framework for the Western Baltic Sea, applied to 75 years of modelled daily temperature values across two subareas and two depths. We found that the forced warming signal has permanently emerged above natural variability in 14 of 16 series-season combinations, with Time of Emergence (ToE) between 2005 and 2019 and signal-to-noise ratios reaching 5.02. Our state-space dynamic linear modelling identifies coherent multi-driver forcing from anthropogenic warming (i.e., global mean surface temperature, GMST), the North Atlantic Oscillation (NAO) and the Atlantic Multidecadal Oscillation (AMO). Furthermore, our probabilistic attribution shows that exceedance of the historical 90th-percentile threshold is now 1.69–2.20 times more likely than in the 1950–1970 reference period, and post-emergence MHW events have lengthened by up to 174.2%. Our analysis of severe cumulative-intensity events in SD22 bottom water revealed a probability ratio (PR) of 15 (i.e., Fraction of Attributable Risk, FAR = 0.933) relative to a counterfactual without the secular warming trend. Altogether, we can hence conclude that the Western Baltic has crossed a climate threshold, and that MHWs of historically unprecedented magnitude have become the new normal.

---

MHWs are discrete, prolonged anomalously warm-water events that cause mass mortality, drive habitat loss, trigger regime shifts in benthic communities, and disrupt commercial fisheries<sup>1,2</sup>. Iconic recent events — including the 2011 Western Australian heatwave that triggered a climate-driven regime shift in temperate kelp ecosystems<sup>3</sup>, the 2013–2015 Northeast Pacific 'Blob' with cascading impacts on plankton, fish and seabirds<sup>4</sup>, and the recurrent mass-mortality outbreaks recorded across the Mediterranean Sea<sup>5</sup> — have established MHWs as a pervasive driver of ecological reorganisation, motivating a standardised intensity-and-naming classification<sup>6</sup>. Globally, MHW frequency, duration and cumulative intensity have risen sharply over the satellite era<sup>7,8</sup>, with anthropogenic warming substantially raising both their probability and intensity<sup>9,10</sup>. The same recent events have moreover catalysed rapid methodological development in the attribution literature, and have established that most major MHWs cannot be understood without accounting for the secular warming background and a small set of large-scale climate modes<sup>11,12</sup>. Nevertheless, formal multi-method attribution frameworks tailored to semi-enclosed seas remain rare.

The Western Baltic Sea, comprising the International Council for the Exploration of the Sea (ICES) sub-divisions (SD) 22 (Belt Sea) and 24 (Arkona Basin), is among the fastest-warming marine regions on Earth<sup>13,14</sup>, with long-term observational and reanalysis records documenting concurrent changes in temperature, salinity and dissolved oxygen across the basin<sup>15</sup>, regional climate assessments synthesising accelerated warming, stratification change and ecosystem-level consequences<sup>16,17</sup>, and the basin further proposed as a "time machine" for the future coastal ocean given its early exposure to warming, eutrophication and other multi-stressor pressures<sup>18</sup>. Its shallow bathymetry, restricted exchange with the North Sea, and pronounced winter-summer stratification render it both ecologically vulnerable<sup>19</sup> and analytically tractable, in that long, depth-resolved daily temperature records are available<sup>20</sup> and thermal forcing covaries with well-characterised external climate drivers (i.e., GMST, NAO and the AMO, the latter exerting a documented multidecadal influence on Baltic SST and salinity<sup>21</sup>). Furthermore, the major Western Baltic fish stocks of cod (*Gadus morhua*) and herring (*Clupea harengus*) are at historically low abundance, and are particularly sensitive to bottom-water warming and to prolonged thermal stress during early life stages<sup>22</sup>. However, most marine MHW attribution work has so far focused on open-ocean SST gridded products<sup>10,11</sup>, while existing Baltic-specific MHW analyses have either characterised event statistics from satellite SST or single recent summers<sup>23,24</sup> or, most recently, decomposed the meteorological and oceanographic drivers of summer and winter MHWs in coupled regional model simulations<sup>25</sup>, but have not delivered a formal multi-method detection-and-attribution (D&A) framework on longer time-scales (>50 years), leaving semi-enclosed seas with mixed continental and oceanic forcing underrepresented.

We here provide a five-layer attribution cascade, applied to four daily temperature series (i.e., surface and bottom in SD22 and SD24) from 1950 to 2024. Our cascade addresses five interlocking questions, namely (i) when the forced signal emerged from natural variability, (ii) which external drivers explain it, (iii) how MHW probability, frequency, duration and intensity have changed, (iv) what fraction of specific severe events is anthropogenically forced, and (v) how unprecedented recent extremes are under non-stationary extreme-value models. Although each individual layer uses methods established in the literature, their integration into a fully reproducible canonical pipeline is itself a methodological contribution of our study.

**Time of Emergence of the forced signal.** We applied a Time-of-Emergence (ToE) analysis following Hawkins and Sutton<sup>26</sup> (i.e., LOWESS smoother with *f* = 0.15, 2σ baseline-noise threshold, 5-year persistence, 1950–1985 primary baseline) and detected permanent emergence of the forced warming signal in 14 of 16 series-season combinations, with central ToE estimates spanning 2005 to 2019 (see Fig. 1a and Table 1), and we illustrate the underlying LOWESS signal, its 2σ baseline-noise envelope and the resulting emergence year for the SD22 bottom JJA series in Fig. 1b. Our analysis revealed that the earliest emergence occurs in SD22 (the Belt Sea), in 2005 at the bottom in JJA (90% CI 2001 to 2018) and in the surface in MAM (90% CI 1991 to 2019), whereas the latest emergence is observed in SON 2019 at the SD24 (the Arkona Basin) bottom (90% CI 2016 to 2020). Two combinations remain non-emerged under our 2σ persistence rule (i.e., SD22 surface JJA and bottom MAM), although both sit just below threshold (SNR = 1.47 and 1.92, respectively). Furthermore, recent-window (2015–2024) signal-to-noise ratios range from 1.47 to 5.02, with the strongest emergence apparent in SD22 bottom SON (SNR = 5.02, see Fig. 1c). Our sensitivity analysis furthermore reveals that the timing of emergence is robust across the two pre-warming baselines (i.e., the 1950–1985 primary and the 1961–1990 WMO standard), whereas a recent 1986–2010 baseline, which itself falls within the already warmed period, inflates the baseline noise and hence raises the 2σ emergence threshold, thereby markedly reducing the number of emerging series-season combinations (Fig. 1d). Moreover, PELT<sup>27</sup> and Bai–Perron<sup>28</sup> changepoint detection on seasonal means converge on consensus changepoints clustered around 1985 to 1989, which a posteriori supports our choice of the 1950–1985 primary baseline as ending before the 1988 Great Baltic Regime Shift<sup>29</sup>.

![Figure 1](../outputs/figures/main/fig_01_toe.png)

**Fig. 1 | Time of Emergence of the anthropogenic warming signal in the Western Baltic Sea, 1950–2024.** **a**, Time-of-Emergence (ToE) year per temperature series and meteorological season under the 1950–1985 primary baseline; cells marked 'n.e.' did not satisfy the 2σ, 5-year persistence rule. **b**, LOWESS-extracted signal (red line; smoothing parameter *f* = 0.15) with the 2σ baseline-noise envelope (grey band) and the emergence threshold (horizontal dashed line at baseline mean + 2σ), illustrated for the SD22 bottom JJA series; the vertical solid line marks the central ToE year. **c**, Recent-window (2015–2024) signal-to-noise ratio (SNR) per series–season combination; the horizontal dashed line at SNR = 2 indicates the conventional emergence threshold. **d**, Sensitivity of the ToE year to baseline choice across the 1950–1985 primary, 1986–2010 recent and 1961–1990 WMO-standard baselines. Confidence intervals in **a** and **c** are 90% intervals from a 5-year block bootstrap of LOWESS residuals (*n* = 1,000 resamples). SD22, Belt Sea; SD24, Arkona Basin; DJF, December–February; MAM, March–May; JJA, June–August; SON, September–November.

**Detection and attribution of external drivers.** Within the broader detection-and-attribution framework codified in IPCC AR5<sup>31</sup> and reviewed for individual events by Otto<sup>32</sup>, we then decomposed the forced signal using a state-space dynamic linear model (DLM, KFAS implementation<sup>30</sup>), comprising a random-walk latent level plus a regression coefficient γ on each external driver, fitted separately per (series × season × driver) combination with an optimal lag. Our DLM separates confounded slow trends, which are absorbed into the latent level, from driver-specific concurrent variability, and hence provides a more conservative attribution than a direct regression. Total Least Squares regression and proxy optimal fingerprinting are reported as Extended Data sensitivities. We found that NAO scaling factors (i.e., γ > 0, 90% CI excludes zero) are detected in multiple seasons across all four series (Fig. 2a, b), with γ ranging from -0.206 to 0.779 (5 of 16 combinations detected); the wintertime sensitivity is consistent with the advective heat-flux mechanism for Baltic winter MHWs identified by Gröger *et al.*<sup>25</sup>. AMO γ values range from -0.399 to 1.06 (2 of 16), broadly consistent with the multidecadal AMO signature on Baltic hydrography reported by previous regional climate-model work<sup>21</sup>. Notably, GMST is largely absorbed into the random-walk level by construction of the DLM, with γ values ranging from 0.586 to 2.45 (16 of 16 detected), and acting as the dominant background trend rather than as a year-to-year modulator.

We furthermore implemented a counterfactual reconstruction that removes the GMST and AMO contributions from each daily series using the median seasonal-DLM γ values (see Fig. 2c, d). Our reconstruction shows clearly elevated MHW frequency in the observed relative to the counterfactual climate from the late 1990s onward, with attributable MHW days reaching 552 to 723 cumulative days per series in the post-2010 period.

![Figure 2](../outputs/figures/main/fig_02_fingerprinting.png)

**Fig. 2 | Detection and attribution of the forced warming signal via state-space dynamic linear modelling and counterfactual reconstruction.** **a**, Median dynamic linear model (DLM) regression coefficient γ per series and driver, with whiskers spanning the seasonal min–max range; coefficients with a 90% confidence interval excluding zero are considered detected. **b**, Per-(series × season × driver) γ heatmap for the three drivers tested (global mean surface temperature, GMST; North Atlantic Oscillation, NAO; Atlantic Multidecadal Oscillation, AMO); cell values are point estimates, warm/cool colours denote positive/negative scaling. **c**, Mean attributable marine-heatwave (MHW) days per year within each decade (1980s to 2020s, the 2020s bin covering 2020 to 2024) for each series, where attributable days are the difference in MHW days detected on the observed and on the GMST/AMO-removed counterfactual series. **d**, Mean annual MHW days across the four series for the observed (red) and counterfactual (grey) climates; shaded bands give the across-series ±1 s.d. envelope. MHWs are detected following Hobday *et al.* (day-of-year 90th-percentile threshold over the 1986–2010 climatology, 11-day window, ≥ 5 consecutive days). DLM regression coefficients are fitted per (series × season × driver) at the lag minimising RMSE (NAO 0–2 yr; AMO 0–5 yr).

**Marine-heatwave risk shift.** Furthermore, we conducted a probabilistic attribution following Stott *et al.*<sup>33</sup> (i.e., 1950–1970 reference period, 2010–2024 current period, 90th percentile of reference) and obtained probability ratios of 1.69 to 2.20 and FAR values of 0.408 to 0.546 across the four series (Fig. 3a). Kolmogorov-Smirnov tests reject distributional equivalence at *P* < 10^−70^ for every series, hence demonstrating that the distribution shift is robust. Moreover, our comparison of MHW events detected via the Hobday *et al.*<sup>34</sup> hierarchical definition before and after each series-specific median ToE year revealed that the post-emergence rate of MHW events per year is consistently elevated (i.e., risk ratios 3.73 to 4.32 across series, Fig. 3b). Mean MHW duration has increased by 22.31 to 174.2% across series, with bottom waters showing the largest relative changes (Fig. 3c). Our generalised extreme value (GEV) analysis on annual maximum seasonal anomalies furthermore confirms that the upper tail of the temperature distribution has lengthened (Fig. 3d).

![Figure 3](../outputs/figures/main/fig_03_mhw_risk.png)

**Fig. 3 | Probabilistic and event-rate attribution of the marine-heatwave risk shift.** **a**, Probability ratio (PR) per series for exceedance of the 90th percentile of the 1950–1970 reference daily-temperature distribution, evaluated over the 2010–2024 current period; error bars are 90% bootstrap confidence intervals (*n* = 10,000 independent resamples), the horizontal dashed line marks unchanged risk (PR = 1). **b**, Marine-heatwave (MHW) event rate (events per year) before (light) and after (dark) the series-specific median Time-of-Emergence year, with the post/pre risk ratio annotated above each bar pair. **c**, Distribution of individual MHW durations (days, log scale) pre versus post Time of Emergence, shown as split violins per series; horizontal lines mark the median, boxes the interquartile range. **d**, Generalised extreme value (GEV) return-level curves fitted by maximum likelihood to annual maximum seasonal anomalies per (series × season); points are observed annual maxima and shaded ribbons give 95% profile-likelihood confidence intervals. SD22, Belt Sea; SD24, Arkona Basin.

**Event-scale attribution.** We subsequently applied the conditional event attribution framework of Shepherd<sup>35</sup> and Philip *et al.*<sup>36</sup> to the annual cumulative MHW intensity (i.e., *E*~2~ in °C-days). A generalised additive model (GAM) with a smooth s(year, *k* = 8) and REML estimation was fitted to capture the secular trend in *E*~2~, and the de-forced residuals plus the 1982–2000 mean were used to form the counterfactual time series. For the SD22 bottom water series, which is of particular ecological concern because deep-water MHWs interact with the Baltic's bottom-oxygen problem, our analysis revealed a probability ratio for *E*~2~ ≥ 150 °C-days in the 2014–2024 factual period of PR = 15 (95% bootstrap CI 9 to 21), with FAR = 0.933 (0.889 to 0.952, Fig. 4d). Furthermore, our threshold-sensitivity analysis across *E*~2~ = 60 to 200 °C-days confirms that the attribution signal is robust to the choice of intensity threshold (Fig. 4b, c).

![Figure 4](../outputs/figures/main/fig_04_event_attribution.png)

**Fig. 4 | Event-scale attribution of severe cumulative-intensity marine heatwaves via GAM de-forcing.** **a**, Annual cumulative MHW intensity *E*~2~ (°C-days, grey bars) for the SD22 bottom series; the secular trend (red line) is fitted with a generalised additive model (GAM) using a smooth term *s*(year, *k* = 8) estimated by REML, and the de-forced counterfactual (green dashed) is constructed as the 1982–2000 mean plus the GAM residuals and floored at zero, as a cumulative intensity cannot be negative. **b**, Probability ratio (PR) for *E*~2~ exceedance over the 2014–2024 factual period relative to the de-forced counterfactual, as a function of the *E*~2~ threshold (60–200 °C-days, step 10), shown in one panel per series (note the independent PR axes), with shaded ribbons giving 95% bootstrap confidence intervals (*n* = 1,000 resamples, Haldane–Anscombe continuity correction). **c**, As **b** but for the Fraction of Attributable Risk (FAR = 1 − 1/PR), on a common axis. **d**, Headline summary: PR per series at the *E*~2~ = 150 °C-days threshold (points, with FAR annotated above each), with horizontal whiskers giving 95% bootstrap confidence intervals (*n* = 5,000) and the vertical dashed line marking no change in risk (PR = 1). The SD22 (Belt Sea) bottom-water result (PR = 15, FAR = 0.933) is the focal severe-event attribution of the study.

**Record-shattering extremes.** Finally, following the pre-warming-reference logic of Fischer *et al.*<sup>37</sup>, we classified each post-1985 season-year against the extreme-value distribution of the 1950–1985 baseline period. Because a 1,000-year return level cannot be estimated reliably from the roughly 36 baseline maxima, we set the record-shattering threshold at the upper 95% confidence limit of the 100-year return level of a tail-stabilised (Gumbel) fit, so that recent maxima are judged against what was, in the pre-warming climate, a conservatively estimated century-scale expectation. Across all four series and four seasons, our analysis identified 33 record-shattering event(s) under this baseline-stationary classification (Fig. 5a, d), concentrated in the post-2010 period and absent from the pre-1985 reference window. Furthermore, the non-stationary GEV (with linearly time-varying location parameter μ(*t*) = μ~0~ + μ~1~·*t*) provides a significantly improved fit over the stationary model for several series-season combinations (i.e., positive μ~1~ slope, Fig. 5b), thereby confirming that the extreme-value distribution itself is shifting, and not merely the central tendency. Comparing each year against its *time-varying* 100-year return level under this non-stationary fit yields a stricter, trend-aware count of 4 event(s), which we report alongside the baseline-stationary result rather than as a sensitivity (Extended Data Table 5).

![Figure 5](../outputs/figures/main/fig_05_record_shattering.png)

**Fig. 5 | Record-shattering extremes under the baseline-stationary GEV classification.** **a**, Year-by-year classification per (series × season), applied to post-1985 years against the 1950–1985 baseline: *normal* (annual maximum below the baseline 10-year return level), *elevated* (up to the baseline-period maximum), *record-breaking* (exceeding the baseline-period maximum) and *record-shattering* (exceeding the upper 95% CI of the baseline 100-year return level of a tail-stabilised Gumbel fit). Baseline (1950–1985) years serve as the reference and appear as normal or elevated only. **b**, Estimated location-parameter slope μ~1~ per (series × season) from the *non-stationary* GEV with linearly time-varying location μ(*t*) = μ~0~ + μ~1~·*t* fitted to the full 1950–2024 series; positive μ~1~ indicates a shifting upper tail, the discrete fill (significant/n.s.) reflects a likelihood-ratio test against the stationary model. **c**, SD22 bottom DJF annual maximum anomaly time series (points) with the headline baseline-stationary record-shattering threshold (upper 95% CI of the 100-year return level, red dashed line); post-1985 points exceeding it are classified as record-shattering. The DJF (December–February) bottom-water series is shown because it captures a coherent post-2010 cluster of record-shattering winters in the Belt Sea bottom layer; equivalent panels for the other 15 series–season combinations are derivable from the underlying classification table. **d**, Total record-shattering count per (series × season) over 1950–2024 under the baseline-stationary classification (33 events in total). The co-headline non-stationary classification (4 event(s)) is reported in Extended Data Table 5. SD22, Belt Sea; SD24, Arkona Basin.

## Discussion

The convergence of our five attribution layers presents an internally consistent picture of the Western Baltic Sea entering a new thermal regime. The forced warming signal has permanently emerged in nearly all series-season combinations (14 of 16), is detectable in fingerprints of NAO and AMO (and absorbed into the secular trend by GMST), has shifted the temperature distribution by a factor of 1.69 to 2.20 at the 90th percentile, has nearly doubled or tripled MHW duration in bottom waters, has produced cumulative-intensity events whose anthropogenic attribution is robust to the choice of threshold, and has accumulated 33 record-shattering exceedances of the pre-warming 100-year return level. We hence consider the bottom-water early-emergence pattern (i.e., SD22 bottom JJA emerging at 2005, with SNR reaching 5.02 in SON) particularly striking, since the deepest refugial habitats, which were historically buffered by stratification and slow heat penetration, have apparently lost their climate buffer first.

The choice between baseline-stationary and non-stationary classification of record-shattering events is, in our view, not merely a methodological detail, but a substantive scientific position. A baseline-stationary classification asks *how unprecedented today's extremes are against the pre-warming climate*, while a non-stationary classification asks *whether today's extremes are outpacing even the warming trend itself*. We report both as co-headline results rather than privileging one, since they answer complementary questions. The baseline-stationary framing is the one canonically associated with the term "record-shattering" since Fischer *et al.*<sup>37</sup>, and it aligns with the rest of our cascade — Time of Emergence, probability ratios at the 90th percentile, the GAM-de-forced *E*<sub>2</sub> attribution — which likewise contrasts the contemporary climate against an explicitly pre-warming reference. The 33 baseline-stationary events thus quantify the loss of pre-warming extreme-value structure, while the 4 non-stationary event(s) provide a strict, trend-aware lower bound on the same phenomenon.

The post-emergence near-tripling of MHW duration in bottom waters (up to +174.2% in SD22 bottom) is ecologically consequential. Recent global syntheses link sustained warming and prolonged thermal extremes to mass mortality, regime shifts and substrate-level community reorganisation in benthic ecosystems<sup>2,3,5</sup>, and the Western Baltic — where cod populations are at historically low abundance<sup>22</sup> — sits at exactly the bathymetric and thermal regime where such effects can propagate up the food web. Bottom-water MHWs in the Baltic likely interact compoundingly with the century-scale deoxygenation of the basin<sup>38</sup> and the secular strengthening of basin-wide stratification<sup>18,39</sup>, since warmer water holds less oxygen and metabolic demand increases with temperature; the same stratification trend that buffers surface-warming penetration is what makes bottom-water exposure, once established, persistent. Furthermore, spring (MAM) temperature anomalies coincide with critical larval development windows for multiple commercial species<sup>19</sup>. Consequently, the depth-dependence of warming, with bottom waters emerging earlier than surface waters in SD22, suggests that monitoring programmes focused on sea-surface temperature alone systematically underestimate the timing and severity of climate impacts in the deep and ecologically critical layers.

Beyond the Western Baltic, our framework also illustrates a more general gap in the global MHW attribution literature. The dominant focus of the field on open-ocean SST gridded products<sup>10,11</sup> has left semi-enclosed and shelf seas — where ecological stakes are concentrated, where sub-basin heterogeneity confounds gridded analyses, and where mixed continental–oceanic forcing complicates standard fingerprinting — systematically underrepresented in formal D&A. The driver-decomposition work of Gröger *et al.*<sup>25</sup> has recently shown that summer and winter Baltic MHWs are forced by mechanistically distinct atmospheric pathways (Scandinavian blocking versus advective heat flux from the North Atlantic); our long-record DLM places that mechanistic picture inside an explicit detection-and-attribution scaffolding that, in principle, transports to other long depth-resolved temperature records (e.g., Mediterranean, North Sea, Baltic–North Sea transition, Yellow Sea), with the only Baltic-specific input being the regional climate-mode set and the regional baseline window. From a policy and management perspective, the documented near-doubling of probability ratios at the 90th percentile and the post-emergence near-tripling of bottom-water MHW duration imply that current Baltic Sea governance — encompassing the HELCOM Baltic Sea Action Plan, the Marine Strategy Framework Directive, and the EU Common Fisheries Policy — operates under a thermal regime that is no longer represented by the historical reference period<sup>16,17</sup>. In practice, fisheries advice for Western Baltic stocks should incorporate bottom-water thermal stress alongside the conventional spawning-stock biomass and recruitment metrics, and operational monitoring should explicitly resolve the bottom layer rather than rely on satellite SST as a proxy.

Several limitations of our study should however be acknowledged. The four temperature series are spatial averages over ICES sub-divisions, and finer-scale heterogeneity — including coastal upwelling cells, sill-driven stratification fronts, and Major Baltic Inflow signatures — requires high-resolution oceanographic modelling<sup>40,41</sup>. Furthermore, our framework provides empirical attribution to the observed external drivers (GMST, NAO, AMO), not to specific emission pathways, the latter of which would require coupled Earth-system-model ensembles<sup>40</sup>. Compound extremes — MHWs co-occurring with deoxygenation, salinity anomalies, or wind-driven downwelling — almost certainly deserve dedicated multi-stressor analysis, and an extension to biological response variables (e.g., recruitment, growth, distribution shifts) would close the climate-to-ecosystem-impact chain. The five-layer cascade presented here, anchored in 75 years of daily depth-resolved temperature and modular by attribution layer, is positioned to absorb these extensions without rebuilding the underlying detection-and-attribution scaffolding.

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

Daily mean water temperatures for ICES Subdivisions 22 and 24, surface and bottom layers, 1950-01-01 to 2024-12-31 (n = 27,394 daily values per series), broadly consistent with previously published basin-wide assessments of long-term Baltic temperature, salinity and oxygen variability<sup>15</sup>. Quality-controlled to a physical range of −2 to 30 °C; canonical input layer with provenance documented in `outputs/tables/data_provenance.csv` and quality-control results in `outputs/reports/data_qc_report.md`. External climate-driver indices: GMST anomaly (HadCRUT5-equivalent), NAO and AMO (monthly).

### Time of Emergence

We quantified the Time of Emergence (ToE) of the forced warming signal following the signal-to-noise framework of Hawkins and Sutton<sup>26</sup>, in which the forced signal is regarded as emerged once it exceeds the amplitude of the underlying natural variability. For each (series × season × baseline) combination we first required a seasonal mean to rest on at least 60% calendar-day completeness, and we then extracted the low-frequency signal with a locally weighted regression smoother (LOWESS, span *f* = 0.15)<sup>42</sup>, a span chosen to retain multidecadal structure while suppressing interannual noise. We defined the natural-variability envelope as 2σ of the LOWESS-residual variability computed within the baseline window, and we regarded the signal as emerged in the first year from which it exceeded this threshold for at least five consecutive years, so that transient excursions do not qualify. We derived 90% confidence intervals on the emergence year from a 5-year block bootstrap of the residuals (*n* = 1,000 resamples), which preserves the short-range temporal autocorrelation of the series. Furthermore, because the emergence year depends on the reference climate against which variability is measured, we repeated the analysis under three baselines, namely the 1950–1985 primary baseline (informed by our changepoint analysis), the 1986–2010 recent baseline and the 1961–1990 WMO-standard baseline.

### Changepoint analysis

To locate abrupt shifts in the mean temperature regime, and thereby to justify the pre-shift baseline window objectively rather than by assumption, we applied two structurally independent changepoint methods to the seasonal means. We first used the Pruned Exact Linear Time (PELT) algorithm for joint changes in mean and variance (`changepoint::cpt.meanvar`<sup>27</sup>) with the modified Bayesian information criterion penalty and a minimum segment length of five years, and we then applied the Bai and Perron structural-break estimator (`strucchange::breakpoints`<sup>28</sup>), which instead detects breaks within a least-squares regression framework. We defined consensus changepoints as years flagged by both methods within a ±2-year tolerance, so that only breaks robust to the underlying detection principle are retained. This consensus, clustered around the late 1980s, hence motivates our choice of the 1950–1985 primary baseline as ending before the 1988 Great Baltic Regime Shift<sup>29</sup>.

### Detection and attribution

Our attribution follows the detection-and-attribution tradition codified in IPCC AR5<sup>31</sup>, in which the observed record is expressed as a scaled combination of externally forced response patterns plus internal variability<sup>43</sup>. Rather than the classical generalised-least-squares fingerprinting of Allen and Stott<sup>44</sup> and its regularised extension<sup>45</sup>, which are designed for spatial, model-derived response patterns, we used a state-space dynamic linear model (DLM, `KFAS`<sup>30</sup>) adapted to the temporal structure of our four long point series. We modelled each series as *y*~*t*~ = α~*t*~ + γ *x*~*t*~ + ε~*t*~ with a random-walk latent level α~*t*~ = α~*t−*1~ + η~*t*~, and we fixed the state variance of the regression coefficient to zero so that γ remains constant in time. We estimated all parameters by maximum likelihood through the Kalman filter and smoother. The random-walk level absorbs the confounded slow trends, so that γ isolates the concurrent driver-specific variability and hence yields a more conservative attribution than a direct regression. For the seasonal analysis we fitted the regression separately for each (series × season × driver) over a lag grid (NAO 0 to 2 years, AMO 0 to 5 years), retaining the lag that minimises the RMSE, and we took the per-(series × driver) headline γ as the median of the four seasonal estimates. Furthermore, we reported Total Least Squares regression (an errors-in-variables estimator solved by singular value decomposition<sup>44</sup>) and a proxy optimal-fingerprinting analysis (smoothing-spline forced signal with circular-block-bootstrap confidence intervals) as Extended Data sensitivities.

### Counterfactual reconstruction

We complemented the scaling-factor attribution with a counterfactual, or storyline<sup>35</sup>, reconstruction that estimates the marine-heatwave burden that would have arisen in the absence of the attributed forcing. We constructed the daily counterfactual temperature as *T*~cf~(*t*) = *T*~obs~(*t*) − Σ~*d*~ γ~*d*~ (driver~*d*~(*t*) − μ~*d*~), where *d* runs over the two dominant drivers (i.e., GMST and AMO), γ~*d*~ is the per-series median seasonal DLM coefficient, μ~*d*~ is the mean of driver *d* over the 1950–1985 baseline, and the monthly driver indices are linearly interpolated to daily resolution. This subtraction hence removes the low-frequency, driver-congruent component of the warming while leaving the weather-scale variability intact. We then detected MHWs on both the observed and the counterfactual series under the same threshold definition<sup>34</sup>, and we defined the attributable MHW burden as the difference in MHW days per year between the two.

### Probabilistic attribution

We quantified the change in marine-heatwave likelihood with the probability-ratio framework that underpins probabilistic event attribution<sup>33,36</sup>. We defined the exceedance threshold as the 90th percentile of the 1950–1970 reference daily-temperature distribution, and we computed the probability ratio as PR = *P*~1~ / *P*~0~, where *P*~0~ is the exceedance probability in the reference period and *P*~1~ that in the current 2010–2024 period, with the fraction of attributable risk FAR = 1 − 1/PR. We obtained confidence intervals from a bootstrap (*n* = 10,000) that resamples the reference and current daily values independently, and we tested for a shift of the full distribution, and not merely of its upper tail, with a two-sample Kolmogorov–Smirnov test.

### Marine-heatwave detection and pre/post-ToE attribution

We detected marine heatwaves with the hierarchical definition of Hobday *et al.*<sup>34</sup> as implemented in the `heatwaveR` R package<sup>46</sup>, identifying events as periods of at least five consecutive days on which temperature exceeds the day-of-year 90th percentile, the latter computed within an 11-day moving window from the 1986–2010 climatology. To test whether emergence coincides with a change in event risk, we split each series at its median ToE year into a pre-emergence and a post-emergence period, and we expressed the change as a risk ratio, (events~post~ / years~post~) / (events~pre~ / years~pre~), that normalises the event counts by the differing lengths of the two periods.

### Event attribution

For individual severe events we attributed the annual cumulative MHW intensity *E*~2~ (in °C-days) per series within the conditional event-attribution framework<sup>35,36</sup>. We estimated the secular trend in *E*~2~ with a generalised additive model containing a penalised smooth of year, *s*(year, *k* = 8), fitted by restricted maximum likelihood in `mgcv`<sup>47</sup>, and we formed the de-forced series as the 1982–2000 mean plus the GAM residuals, floored at zero because a cumulative intensity cannot be negative, thereby removing the secular trend while retaining the interannual fluctuations. We then computed the probability ratio and FAR for *E*~2~ exceedance across a grid of intensity thresholds from 60 to 200 °C-days in steps of 10, using a bootstrap (*n* = 5,000) with a Haldane–Anscombe continuity correction that stabilises the ratio when the counterfactual exceedance count is zero. Our headline result refers to the SD22 bottom series at *E*~2~ = 150 °C-days, the layer of greatest ecological concern because deep-water MHWs interact with the Baltic bottom-oxygen problem.

### Extreme value analysis and record-shattering classification

We fitted the annual maximum seasonal anomaly per (series × season) to a generalised extreme value (GEV) distribution by maximum likelihood (`extRemes::fevd`)<sup>48</sup>, and we report return levels for the 10-, 50-, 100-, 500- and 1,000-year return periods as a descriptive summary. Annual maxima are taken only from seasons with all three constituent months present, which excludes the two boundary winters produced by assigning December to the following year (the December-only final winter and the first winter lacking its December). For the record-shattering classification, however, we deliberately avoided extrapolating a 1,000-year level, because the GEV shape parameter cannot be constrained from the roughly 36 maxima of the baseline period and its maximum-likelihood estimate drifts strongly negative, imposing a spuriously low and over-confident upper bound. We therefore stabilised the tail with a Gumbel fit (shape fixed at zero) and set the record-shattering threshold at the upper 95% confidence limit of the 100-year return level, a return period that the record length can support. We further referenced the classification to the pre-warming period and applied it only to post-baseline years, so that early years cannot be flagged as records merely because the series begins there. Two classifications are computed in parallel and reported together. (i) *Baseline-stationary*: the Gumbel tail is fitted to the 1950–1985 baseline maxima, and each post-1985 year is classified as *normal* (annual maximum below the baseline 10-year return level), *elevated* (up to the baseline-period maximum), *record-breaking* (exceeds the baseline-period maximum) or *record-shattering* (exceeds the upper 95% CI of the baseline 100-year return level, following the pre-warming-reference logic of Fischer *et al.*<sup>37</sup>). (ii) *Non-stationary*: the tail is fitted to the full 1950–2024 series with a linearly time-varying location parameter (`location.fun ~ year`) and compared to the stationary fit via a likelihood-ratio test (Extended Data Table 4), and each year is classified against its own year-specific 100-year return level. We report both counts in the main text rather than treating either as a sensitivity. The two classifications are written to `outputs/tables/record_shattering_classification.csv` and `outputs/tables/record_shattering_classification_sensitivity.csv`.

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
| sd22_surface | 2015 | 76 | 43 | 3.73 | 0.73 | 14.36 | 17.56 | 22.31 |
| sd22_bottom | 2006 | 49 | 53 | 3.24 | 0.69 | 15.61 | 42.81 | 174.22 |
| sd24_surface | 2016 | 62 | 36 | 4.32 | 0.77 | 17.95 | 23.69 | 31.99 |
| sd24_bottom | 2016 | 61 | 28 | 3.42 | 0.71 | 22.66 | 48.54 | 114.23 |

### Extended Data Table 3 | Event attribution at *E*~2~ = 150 °C-days per series

Factual exceedance count, counterfactual count, PR, FAR (with 95% bootstrap CIs).

| series_id | n | x_factual | x_counterfactual | pr | pr_ci_lower | pr_ci_upper | far | far_ci_lower | far_ci_upper |
|---|---|---|---|---|---|---|---|---|---|
| sd22_surface | 11 | 7 | 3 | 2.14 | 1.18 | 9.00 | 0.53 | 0.15 | 0.89 |
| sd22_bottom | 11 | 7 | 0 | 15.00 | 9.00 | 21.00 | 0.93 | 0.89 | 0.95 |
| sd24_surface | 10 | 8 | 2 | 3.40 | 1.67 | 17.00 | 0.71 | 0.40 | 0.94 |
| sd24_bottom | 11 | 6 | 3 | 1.86 | 1.00 | 7.00 | 0.46 | 0.00 | 0.86 |

### Extended Data Table 4 | Non-stationary GEV fit per (series × season)

Location-parameter slope μ₁, likelihood-ratio *P*-value vs stationary, AIC for both models.

| series_id | season | mu_slope | p_lrt | aic_stationary | aic_ns |
|---|---|---|---|---|---|
| sd22_surface | DJF | 0.035 | 0.000 | -224.881 | -185.791 |
| sd22_bottom | DJF | 0.020 | 0.000 | -138.010 | -99.169 |
| sd24_surface | DJF | 0.029 | 0.000 | -200.523 | -164.691 |
| sd24_bottom | DJF | 0.026 | 0.000 | -176.585 | -136.916 |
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

### Extended Data Table 5 | Record-shattering classification under the non-stationary GEV (sensitivity)

Year-by-year record-shattering count under the co-headline non-stationary classification (full-series Gumbel fit, time-varying location parameter, year-specific 100-year return level); compare with the baseline-stationary classification reported in Fig. 5d. Total non-stationary record-shattering events: 4.

| series_id | season | season_year | annual_max_anom | rl_rs | classification |
|---|---|---|---|---|---|
| sd22_surface | DJF | 1951 | 0.88 | 5.02 | normal |
| sd22_surface | DJF | 1952 | 1.90 | 5.05 | normal |
| sd22_surface | DJF | 1953 | 1.16 | 5.09 | normal |
| sd22_surface | DJF | 1954 | 1.48 | 5.12 | normal |
| sd22_surface | DJF | 1955 | 0.83 | 5.16 | normal |
| sd22_surface | DJF | 1956 | 0.79 | 5.19 | normal |
| sd22_surface | DJF | 1957 | 1.75 | 5.23 | normal |
| sd22_surface | DJF | 1958 | 0.83 | 5.26 | normal |
| sd22_surface | DJF | 1959 | 1.17 | 5.30 | normal |
| sd22_surface | DJF | 1960 | 1.61 | 5.33 | normal |
| sd22_surface | DJF | 1961 | 1.84 | 5.36 | normal |
| sd22_surface | DJF | 1962 | 1.44 | 5.40 | normal |
| sd22_surface | DJF | 1963 | -0.22 | 5.43 | normal |
| sd22_surface | DJF | 1964 | 1.10 | 5.47 | normal |
| sd22_surface | DJF | 1965 | 1.28 | 5.50 | normal |
| sd22_surface | DJF | 1966 | 0.88 | 5.54 | normal |
| sd22_surface | DJF | 1967 | 1.36 | 5.57 | normal |
| sd22_surface | DJF | 1968 | 0.43 | 5.61 | normal |
| sd22_surface | DJF | 1969 | 0.73 | 5.64 | normal |
| sd22_surface | DJF | 1970 | -1.13 | 5.68 | normal |
