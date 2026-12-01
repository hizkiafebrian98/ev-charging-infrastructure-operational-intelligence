# Phase 5.7 — Business Interpretation

## 1. Executive summary

This case study combines two complementary but distinct perspectives:

- **AFDC:** US charging-infrastructure inventory snapshots, 2020–2026.
- **CHARGED:** Hourly operations from 229 DBSCAN-generated virtual sites in Los Angeles, April–September 2023.

The AFDC inventory increased from 27,409 station records in 2020 to 84,538 in 2026, an increase of 57,129 (208.43%) and a CAGR of 20.65%. Geographic concentration persisted: California represented 24.09% of the primary state-coded inventory in 2026. The reported DC Fast equipment share increased from 14.82% in 2020 to 25.88% in 2026, subject to reporting-coverage limitations.

CHARGED recorded 7,164,856.795 kWh across 1,005,768 site-hour observations. Energy contribution was uneven: the top 10 sites represented 27.44% of network energy, and Site 33 contributed 8.71%. Five sites had zero recorded energy and duration throughout the observation period. Monthly and hourly patterns varied. Weather variables added modest incremental in-sample explanatory power after temporal controls, but the tested individual and joint weather effects were not statistically significant under HAC inference. Spatial findings were specification-sensitive.

The project supports monitoring and investigation priorities. It does not independently establish investment returns, infrastructure adequacy, site utilization, customer demand, operational failure, or causal weather and spatial effects.

## 2. Stakeholders and evidence framework

| Stakeholder | Decision interest |
|---|---|
| Infrastructure investors and planners | Where to investigate infrastructure development and investment opportunities |
| Charging network operators | How to monitor and manage existing infrastructure |
| Government and policy analysts | How to evaluate infrastructure development relative to public need |

Distinguish:
1. **Analytical finding:** a result directly produced by documented analysis.
2. **Business interpretation:** a reasonable interpretation of the finding.
3. **Recommendation:** a proposed action requiring stakeholder judgment.
4. **Additional evidence:** data needed before a stronger decision can be made.

Priority labels are qualitative business judgments, not statistical outputs or measured impact scores.

## 3. BI-01 — US EV charging infrastructure expansion

**Finding:** Recorded station inventory increased from 27,409 in 2020 to 84,538 in 2026. The 2020–2026 increase was 57,129 records (208.43%), with a 20.65% CAGR. The largest annual growth was 58.06% in 2022; the smallest was 4.78% in 2026.

**Interpretation:** The documented infrastructure base expanded substantially. This increases the importance of both infrastructure development and management of existing assets.

**Recommendations:**
- Develop consistent infrastructure market monitoring.
- Evaluate regional opportunities rather than relying only on national growth.
- Monitor the installed infrastructure base and its operational performance.
- Assess opportunities using demand and financial evidence.

**Limitations:** Snapshot changes do not verify station openings or closures. Reporting coverage and classification changes may affect observed growth. Inventory growth is not a direct measure of EV adoption, charging demand, utilization, or profitability.

## 4. BI-02 — Geographic distribution and market concentration

**Finding:** The primary geography includes 50 states plus Washington, DC. California had 20,356 station records in 2026, equal to 24.09% of the 84,500 primary state-coded records (or 24.08% of the full 84,538 national inventory). Its share peaked at 29.09% in 2022.

The state-level Gini series for 2020–2026 was 0.5867, 0.5866, 0.6223, 0.6126, 0.6011, 0.5960, and 0.5927.

**Interpretation:** Infrastructure growth did not eliminate geographic concentration. Concentration peaked in 2022 and subsequently declined, but the 2026 Gini remained slightly higher than in 2020.

**Recommendations:**
- Develop regional market profiles.
- Compare infrastructure with EV registrations, population, and traffic.
- Evaluate geographic coverage using travel-time and road-network measures.
- Investigate potential gaps using demand-adjusted accessibility measures.

**Limitations:** Station counts alone cannot establish underserved status, accessibility, infrastructure adequacy, or unmet demand. State concentration calculations use the primary state-coded universe; retain the denominator distinction. The calculation provenance for the Gini series remains to be confirmed against the original SQL/notebook source.

## 5. BI-03 — Charging technology composition

**Finding:** Reported DC Fast share increased from 14.82% in 2020 to 25.88% in 2026 (+11.06 percentage points). Level 2 declined from 82.00% to 73.01%; Level 1 declined from 3.19% to 1.11%.

**Interpretation:** The reported equipment-count mix had a larger DC Fast share in 2026. This suggests a shift in the composition of documented equipment, but varying reporting coverage prevents a definitive conclusion about the actual national equipment mix.

**Recommendations:**
- Monitor equipment composition using consistent reporting definitions.
- Assess technology mix by region and transportation corridor.
- Compare opportunities using capital cost, utilization, operating cost, and demand.
- Improve equipment reporting consistency.

**Limitations:** Missing equipment counts are not zero. Equipment-count shares do not measure capacity, utilization, reliability, or revenue. Exact source calculation provenance remains to be verified.

## 6. BI-04 — Operational performance and site-level energy concentration

**Finding:** The network contains 229 virtual sites, 506 registered chargers, and 1,005,768 hourly site observations. Total recorded energy was 7,164,856.795 kWh and total duration was 1,031,101.565 hours. The top 5, 10, and 20 sites represented 18.32%, 27.44%, and 38.77% of energy.

Site 33 recorded 623,872.47 kWh (8.71%). Sites 128, 143, 155, 156, and 178 recorded zero energy and duration across all 4,392 hourly observations; collectively they had eight registered chargers.

**Interpretation:** Recorded energy contribution is uneven. Site 33 is influential in aggregate metrics. The five zero-activity sites warrant investigation.

**Recommendations:**
- Monitor site-level energy and material changes at high-contribution sites.
- Validate operational status and source records for zero-activity sites.
- Track top-5, top-10, and top-20 energy concentration.
- Benchmark sites using appropriate operational and infrastructure characteristics.
- Flag unusual, zero, or missing operational records for review.

**Limitations:** Zero recorded activity does not prove equipment failure, unavailability, abandonment, or lack of customer use. Site 33's high contribution does not establish error or commercial superiority. Hourly aggregates are not individual sessions. Energy contribution is not utilization, demand, or profitability.

**Metric qualification:** The validated source inventory confirms 506 chargers. An earlier EDA record used 450 chargers for charger-count distributions and correlations; that discrepancy is unresolved. Do not use the earlier charger-count correlations as final until recalculated from the validated 506-charger site counts.

## 7. BI-05 — Temporal patterns and demand management

**Finding:** Monthly average daily network energy was 40,532.11 kWh in April, 43,971.94 in May, 39,111.47 in June, 38,059.28 in July, 33,673.52 in August, and 39,623.43 in September. May was highest; August was lowest. Energy declined approximately 23.42% from May to August, then recovered approximately 17.67% in September.

Weekday mean energy was 1,647.85 kWh across 3,120 site-hour observations (130 days); weekend mean energy was 1,590.85 kWh across 1,272 observations (53 days). Weekday mean was approximately 3.58% higher. This is descriptive; statistical significance was not established.

Average energy per site-hour ranged from approximately 9.6224 kWh at 02:00 to 5.0326 kWh at 18:00.

**Interpretation:** Recorded charging energy varies over time. Operators should compare performance with historically comparable periods rather than relying only on a single network-wide average.

**Recommendations:**
- Compare hourly energy with historical observations for comparable periods.
- Monitor monthly average daily energy.
- Maintain descriptive weekday/weekend benchmarks.
- Investigate deviations from established hourly patterns.
- Develop forecasting only with suitable additional variables and validation.

**Limitations:** The dataset covers six months. Hourly site energy is not customer arrival demand or occupancy. Weekday/weekend differences are descriptive. Monthly changes do not establish seasonal causality. The 9.6224/5.0326 values are per site-hour; older aggregate network-hour figures use a different grain.

## 8. BI-06 — Weather and environmental intelligence

**Finding:** Weather regression with temporal controls showed modest incremental in-sample fit. Model 2 R-squared was 0.8373, adjusted R-squared 0.8241, and weather-block partial R-squared 0.011778. Individual weather predictors and joint HAC Wald tests were not statistically significant under the tested specifications.

**Interpretation:** The available analysis does not demonstrate a statistically significant incremental weather association after temporal controls under the tested HAC estimators. This is not evidence that weather has no effect.

**Recommendations:**
- Retain weather as a candidate explanatory factor for future, better-powered analysis.
- Collect longer periods and operational context.
- Use out-of-sample validation before considering forecasting.
- Monitor residual dependence and model stability.

**Limitations:** Observational data from six months in one city, strong residual autocorrelation, high model parameter count, and no established out-of-sample validation. HAC standard errors do not remove residual autocorrelation or establish causality.

## 9. BI-07 — Spatial intelligence and geographic operational patterns

**Finding:** Phase 5.6 Haversine nearest-neighbor distances had a mean of 0.956231 km, median 0.635277 km, and maximum 7.061318 km. Under the primary log-energy symmetrized KNN k=8 specification, Moran's I was 0.06457 with permutation p=0.0179. Raw-energy Moran's I was −0.02051 with p=0.2765.

Local Moran analysis with BH FDR identified four sites: 170, 157, 195 (High–Low) and 208 (Low–Low). No FDR-significant High–High clusters were identified.

**Interpretation:** Spatial structure is modest and transformation-sensitive. Local results depend on the spatial weights and multiple-testing specification.

**Recommendations:**
- Investigate flagged sites with operational and geographic context.
- Treat KNN as a sensitivity-tested analytical neighborhood.
- Add road-network, demand, and accessibility data before planning conclusions.
- Keep spatial statistics tied to their exact variable transformation and weights specification.

**Limitations:** Phase 4 stored-distance and Phase 5.6 Haversine results differ slightly; their exact formulas and coordinate inputs remain to be reconciled. Phase 4 EDA reported zero FDR-significant local energy sites, while Phase 5.6 identified four under a different specification. Spatial proximity is not road accessibility, service coverage, demand, or underserved status.

## 10. Cross-cutting limitations and additional data

The project does not independently measure:
- Individual charging sessions, vehicle arrivals, or charger occupancy.
- Charger uptime, maintenance, or verified equipment failure.
- Revenue, capital expenditure, operating expenditure, or profitability.
- EV registrations, population, traffic, and demand-adjusted accessibility.
- Road-network travel time or service coverage.

The 229 CHARGED sites are DBSCAN-generated virtual clusters. AFDC snapshot records and CHARGED virtual sites are not equivalent units.

## 11. Overall business conclusion

The evidence supports differentiated monitoring of infrastructure growth, site-level energy contribution, temporal variation, weather-model uncertainty, and spatial outliers. Stronger investment, policy, accessibility, utilization, or causal decisions require additional data and validation beyond this project.
