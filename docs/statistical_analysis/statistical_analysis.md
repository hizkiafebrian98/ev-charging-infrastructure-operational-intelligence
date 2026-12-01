# Phase 5 — Statistical Analysis

## 1. Executive overview

Phase 5 examines infrastructure inventory, site-level operations, temporal variation, weather associations, and spatial structure. The purpose is to quantify patterns and uncertainty, not to infer causal effects unsupported by the observational data.

The two data domains remain separate:

| Domain | Population and period | Analytical focus |
|---|---|---|
| AFDC | US inventory snapshots, 2020–2026 | Inventory growth, state concentration, equipment composition |
| CHARGED | 229 DBSCAN-generated Los Angeles virtual sites, Apr 1–Sep 30 2023 | Site performance, temporal variation, weather regression, spatial association |

CHARGED comprises 4,392 hourly timestamps, 183 local dates, 229 sites, and 1,005,768 site-hour observations.

## 2. Phase 5.1 — Preparation

The statistical scope was set to balanced statistical depth without adding external datasets. The analytical foundation consists of the existing PostgreSQL schemas and seven analytical views:

- `analytics.vw_afdc_annual_inventory`
- `analytics.vw_afdc_state_inventory`
- `analytics.vw_afdc_station_details`
- `analytics.vw_charged_site_performance`
- `analytics.vw_charged_temporal_patterns`
- `analytics.vw_charged_weather_impact`
- `analytics.vw_charged_spatial_intelligence`

Phase 4 validation reports that all seven views passed their relevant structural and metric checks. This is not equivalent to independently rerunning every Phase 5 statistical calculation.

## 3. Phase 5.2 — AFDC infrastructure statistics

### 3.1 Annual inventory

| Year | Station records |
|---:|---:|
| 2020 | 27,409 |
| 2021 | 31,895 |
| 2022 | 50,412 |
| 2023 | 57,798 |
| 2024 | 69,390 |
| 2025 | 80,684 |
| 2026 | 84,538 |

- Absolute increase, 2020–2026: **57,129**
- Total growth: **208.43%**
- CAGR: **20.65%**
- Largest annual growth: **58.06% in 2022**
- Smallest annual growth: **4.78% in 2026**

These are changes in recorded snapshot inventory. They do not prove physical station openings or closures. The 2026 snapshot may represent an incomplete reporting period.

### 3.2 State concentration

The primary geographic analysis includes 50 states plus Washington, DC. It excludes records outside that primary state-coded universe.

| Year | State-level Gini |
|---:|---:|
| 2020 | 0.5867 |
| 2021 | 0.5866 |
| 2022 | 0.6223 |
| 2023 | 0.6126 |
| 2024 | 0.6011 |
| 2025 | 0.5960 |
| 2026 | 0.5927 |

California had 20,356 station records in 2026:
- 24.09% of the primary state-coded universe of 84,500 records.
- 24.08% of the full national inventory of 84,538 records.
- Its state share peaked at 29.09% in 2022.

The denominator distinction is material and must be retained in reporting. State concentration is not the same as infrastructure inadequacy or underserved status.

**Provenance qualification:** These values are documented in the consolidated business interpretation. Their exact SQL/notebook calculation source has not been inspected and reproduced in the available Phase 5.8 evidence. Treat them as documented historical results, not independently re-executed statistics.

### 3.3 EVSE composition

Reported equipment-count composition:

| Equipment category | 2020 | 2026 | Change |
|---|---:|---:|---:|
| DC Fast | 14.82% | 25.88% | +11.06 percentage points |
| Level 2 | 82.00% | 73.01% | −8.99 percentage points |
| Level 1 | 3.19% | 1.11% | −2.08 percentage points |

Only endpoint percentages are included in the consolidated evidence. Reporting coverage varies by category and year. Missing equipment counts are not zero. Equipment-count shares do not measure capacity, utilization, reliability, or revenue.

**Provenance qualification:** Exact calculation SQL and denominator handling have not been re-executed as part of this documentation pass.

## 4. Phase 5.3 — CHARGED operational statistics

### 4.1 Network-level summary

| Metric | Result |
|---|---:|
| Virtual sites | 229 |
| Registered chargers | 506 |
| Site-hour observations | 1,005,768 |
| Total recorded energy | 7,164,856.795 kWh |
| Total recorded duration | 1,031,101.565 hours |

The site and charger source assessment confirms 506 unique charger IDs, no duplicate IDs, no missing values, no orphan charger references, and agreement between charger records and `sites.charger_num` for all 229 sites.

### 4.2 Site energy concentration

| Metric | Result |
|---|---:|
| Top 5 sites' energy share | 18.32% |
| Top 10 sites' energy share | 27.44% |
| Top 20 sites' energy share | 38.77% |
| Site-level energy Gini | 0.5217 |

Site 33 recorded 623,872.47 kWh, representing 8.71% of network energy. This is an influential observation, not automatically an error or a superior commercial site.

Five sites—128, 143, 155, 156, and 178—recorded zero energy and zero duration across the 4,392 hourly observations. They collectively had eight registered chargers. Zero recorded activity does not establish equipment failure, unavailability, abandonment, or absence of customer use.

### 4.3 Charger-count association: qualification required

An earlier EDA record reports 450 chargers across 229 sites and correlations between charger count and total energy of Pearson **0.4417** and Spearman **0.7481**.

The validated source inventory, however, contains **506** unique chargers and confirms the site-level counts for all 229 sites. The available records do not explain the earlier 450 count. Consequently:
- 506 is the supported infrastructure inventory count.
- The earlier 450-based charger-count distribution and correlations require recalculation or source-level confirmation before being treated as final.
- Do not infer a cause for the discrepancy without evidence.

### 4.4 Energy and duration association

Reported correlations:
- Pearson: **0.9592**
- Spearman: **0.9814**

The relationship is strong and positive. Accumulated duration is not charger occupancy, and correlation does not establish causality.

### 4.5 Metadata reconciliation

The sum of site metadata `total_volume` is 13,369,061.15 kWh, compared with 7,164,856.80 kWh from hourly operational records, a ratio of approximately 1.87. These are different measures and must not be substituted for one another. Hourly operational energy is the primary measure for hourly analysis.

For 224 sites with nonzero duration, aggregate energy divided by duration had:
- Mean: 7.497 kW
- Median: 6.600 kW
- Maximum: 56.224 kW

This ratio is not rated power, instantaneous power, or charger utilization.

## 5. Phase 5.4 — CHARGED temporal analysis

All temporal dimensions use `America/Los_Angeles`. The analysis covers 183 consecutive dates, April 1 through September 30, 2023. The temporal analytical view contains 37 rows: 24 hourly groups, 7 weekday groups, and 6 monthly groups.

### 5.1 Monthly average daily network energy

| Month | Average daily network energy |
|---|---:|
| April | 40,532.11 kWh |
| May | 43,971.94 kWh |
| June | 39,111.47 kWh |
| July | 38,059.28 kWh |
| August | 33,673.52 kWh |
| September | 39,623.43 kWh |

May was highest and August lowest. Average daily energy declined approximately 23.42% from May to August, then recovered approximately 17.67% in September.

### 5.2 Weekday versus weekend

| Day type | Site-hour observations | Distinct days | Mean energy |
|---|---:|---:|---:|
| Weekday | 3,120 | 130 | 1,647.85 kWh |
| Weekend | 1,272 | 53 | 1,590.85 kWh |

The weekday mean is approximately 3.58% higher than the weekend mean. This is descriptive evidence; statistical significance has not been established in the consolidated business interpretation.

### 5.3 Hour-of-day profile

Average energy per site-hour ranged from approximately:
- 9.6224 kWh at 02:00
- 5.0326 kWh at 18:00

These per-site-hour figures must not be confused with the earlier network-hour aggregate values (2,203.52 kWh at 02:00 and 1,152.47 kWh at 18:00). The analytical grains differ.

### 5.4 Daily distribution

There were 183 daily observations:
- Mean: 39,152.22 kWh
- Median: 40,131.04 kWh
- Standard deviation: 4,733.67 kWh
- Minimum: 27,322.22 kWh (June 18)
- Maximum: 47,819.45 kWh (May 20)

The maximum-to-minimum difference was approximately 42.9%. These values are descriptive and do not automatically identify operational anomalies.

## 6. Phase 5.5 — Weather regression

### 6.1 Data structure

- 4,392 unique hourly timestamps.
- Continuous hourly coverage.
- 229 site-hour records represented at each timestamp.
- Weather observations are hourly and shared across sites; the 1,005,768-row joined fact table repeats each hourly weather value across 229 sites.

### 6.2 Model comparison

| Metric | Model 1 | Model 2 |
|---|---:|---:|
| R-squared | 0.8184 | 0.8373 |
| Adjusted R-squared | 0.8092 | 0.8241 |
| AIC | 59,395.48 | 59,143.81 |
| BIC | 60,762.42 | 61,245.31 |
| Residual SD | 204.1987 | 196.0195 |
| RSS | 174.2104m | 156.1152m |
| Parameters | 214 | 329 |

Model 2 uses corrected month-hour fixed effects. Its weather block partial R-squared was **0.011778**. The temporal-only Model 3 had R-squared 0.8353, adjusted R-squared 0.8224, RSS 157.9758m, AIC 59,179.85, BIC 61,230.25, and 321 parameters.

### 6.3 Diagnostics and inference

Residual autocorrelation was severe:
- Durbin–Watson: 0.286
- ACF lag 1: 0.856733
- ACF lag 24: 0.474977
- ACF lag 168: 0.614685
- Ljung–Box p-values: 0 at checked lags

HAC joint Wald test p-values for the weather block:
- 24 lags: 0.475967
- 48 lags: 0.634406
- 168 lags: 0.520102

None of the eight weather predictors was individually significant under the tested HAC specifications. The joint tests were also not significant.

The results suggest modest incremental in-sample fit from the weather block, but no statistically significant individual or joint weather effect under the tested HAC estimators. This is not proof that weather has no effect.

### 6.4 Limitations

The study is observational, covers six months in one city, has strong residual autocorrelation, and uses a high-parameter model. HAC standard errors do not eliminate residual autocorrelation. No out-of-sample forecasting validation was established. Do not make causal or forecasting claims.

## 7. Phase 5.6 — Spatial analysis

### 7.1 Site data and weights

The spatial analysis used 229 sites with six variables: `site_id`, `latitude`, `longitude`, `charger_num`, `total_volume`, and `total_duration`. No missing values or duplicate site IDs were reported.

Coordinates were projected from EPSG:4326 to EPSG:32611. A directed KNN k=8 graph contained 1,832 links; symmetrizing by union produced 2,260 links, with 8–16 neighbors per site, one connected component, and no islands.

### 7.2 Global Moran's I

| Energy representation | Moran's I | Permutation p-value |
|---|---:|---:|
| Raw energy | −0.0205148 | 0.2765 |
| Log energy | +0.0645724 | 0.0179 |

The primary log-energy specification used symmetrized KNN k=8, row-standardized weights, and 9,999 permutations. The log-energy result indicates modest positive global spatial autocorrelation under that specification; the raw-energy result does not.

### 7.3 KNN sensitivity

| k | Moran's I | Permutation p-value | Components |
|---:|---:|---:|---:|
| 4 | 0.13179 | 0.0041 | 4 |
| 6 | 0.09358 | 0.0078 | 1 |
| 8 | 0.06457 | 0.0179 | 1 |
| 10 | 0.06238 | 0.0153 | 1 |
| 12 | 0.05185 | 0.0187 | 1 |

Excluding Site 33 and reconstructing KNN weights produced log-energy Moran's I of 0.07220 and permutation p-value 0.0112.

### 7.4 Local Moran's I

The local analysis used log energy, symmetrized KNN weights, 9,999 permutations, and a fixed seed of 42. Benjamini–Hochberg FDR correction identified four significant sites:

| Site | Quadrant | Local Moran's I | Adjusted p-value |
|---:|---|---:|---:|
| 170 | High–Low | −0.127590 | 0.022900 |
| 157 | High–Low | −0.814568 | 0.022900 |
| 195 | High–Low | −0.554307 | 0.028625 |
| 208 | Low–Low | +0.369416 | 0.028625 |

No FDR-significant High–High clusters were identified in this specification.

### 7.5 Distance reconciliation

Phase 4 stored-distance nearest-neighbor results:
- Mean 0.9562 km
- Median 0.6343 km
- Minimum 0.0820 km
- Maximum 7.0475 km
- Standard deviation 0.9558 km

Phase 5.6 Haversine recomputation:
- Mean 0.956231 km
- Median 0.635277 km
- Minimum 0.081918 km
- Maximum 7.061318 km

The differences are small but the exact generation formula and coordinate inputs for both paths have not been established in the available documentation. Keep the two methods separately labeled until reconciled.

### 7.6 Spatial interpretation safeguards

KNN neighborhoods are analytical constructs, not service areas. Proximity does not establish road accessibility, charging availability, demand, capacity adequacy, or underserved status. The 229 sites are DBSCAN-generated virtual sites, not necessarily independently verified physical stations.

Phase 4 EDA reported zero FDR-significant local energy sites, while Phase 5.6 identified four under a different log-energy and symmetrized KNN specification. These results should not be silently combined.

## 8. Overall methodological safeguards

1. AFDC snapshot differences do not establish physical station openings or closures.
2. AFDC equipment reporting coverage varies; NULL is not zero.
3. AFDC and CHARGED represent different populations and must not be combined as equivalent observations.
4. CHARGED virtual sites are DBSCAN-generated clusters, not necessarily independently verified physical stations.
5. CHARGED hourly observations are site-hour aggregates, not individual sessions.
6. Energy per registered charger is not utilization.
7. Zero energy and duration do not prove equipment failure.
8. Weather relationships are observational; HAC does not remove residual autocorrelation or establish causality.
9. KNN neighborhoods are analytical constructs, not service areas.
10. Statistical significance and practical significance are distinct.

## 9. Traceability and verification status

| Item | Status |
|---|---|
| Phase 4 seven-view structural/metric validation | Passed, per validation record |
| CHARGED energy/duration and top-N concentration | Reconciled with Phase 4 |
| CHARGED source charger count | 506 confirmed |
| Earlier 450-based charger correlations | Requires recalculation/provenance |
| AFDC Gini and EVSE calculations | Documented; source-level calculation not reproduced in this pass |
| Temporal view and six monthly values | Reconciled with Phase 4 |
| Weekday/weekend values | Documented and grain clarified; formal significance not established |
| Weather regression statistics | Documented from notebook output; clean-kernel rerun not confirmed |
| Spatial inference | Documented from notebook output; specification differences retained |
| Phase 4 vs Phase 5.6 distance formula | Not reconciled |
| Clean-kernel notebook execution | Not confirmed |
| Git commit/push | Not performed/confirmed |

## 10. Phase 5 conclusion

Phase 5 has produced a coherent descriptive and statistical account of infrastructure inventory, site-level operational concentration, temporal variation, weather associations, and spatial structure. The findings support monitoring and further investigation, not causal conclusions, direct utilization measurement, investment returns, or proof of infrastructure adequacy.

This documentation package is suitable for review and repository publication with the verification qualifications above. Notebook reproducibility and Git publication must be confirmed separately.
