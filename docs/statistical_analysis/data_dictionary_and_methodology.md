# Phase 5 — Data Dictionary and Methodology Notes

## 1. Dataset boundaries

### AFDC
US charging station inventory snapshots from 2020–2026. Station records, state-coded records, and EVSE equipment counts are distinct measures. The state concentration analysis uses 50 states plus Washington, DC; the full national inventory includes records outside that primary geography.

### CHARGED
Los Angeles operational data from April 1 through September 30, 2023:
- 229 DBSCAN-generated virtual sites.
- 506 registered charger records.
- 4,392 hourly timestamps.
- 183 local calendar days.
- 1,005,768 site-hour observations.

## 2. Analytical grains

| Object | Grain |
|---|---|
| `charged.sites` | One row per virtual site |
| `charged.chargers` | One row per charger |
| `charged.hourly_operations` | One row per site and timestamp |
| `charged.weather_hourly` | One row per timestamp |
| `charged.site_distances` | One row per origin-site and neighbor-site pair |
| `analytics.vw_charged_site_performance` | One row per site |
| `analytics.vw_charged_temporal_patterns` | One row per temporal period |
| `analytics.vw_charged_weather_impact` | One row per hourly weather observation |
| `analytics.vw_charged_spatial_intelligence` | One row per site |

All CHARGED temporal dimensions use `America/Los_Angeles`.

## 3. Metric definitions and safeguards

- **Recorded energy (`volume_kwh`):** accumulated energy in kWh, not session count.
- **Recorded duration (`duration_hours`):** accumulated charging duration, not charger occupancy.
- **Energy per registered charger:** cumulative site energy divided by registered charger count; not utilization.
- **Energy/duration ratio:** aggregate energy divided by accumulated duration; not rated or instantaneous charger power.
- **Average daily network energy:** daily network energy summarized within a month, enabling comparison across months of different lengths.
- **Per-site-hour average:** average over site-hour observations; do not conflate with network total per timestamp.
- **State share:** must state whether denominator is primary state-coded inventory or full national inventory.
- **Equipment share:** reported equipment counts with reporting coverage caveats; NULL is not zero.
- **Gini coefficient:** concentration/inequality of the defined distribution; it does not establish access or adequacy.
- **Moran's I:** spatial autocorrelation conditional on the selected variable, transformation, weights, and inference procedure.
- **Nearest-neighbor distance:** geographic proximity in the supplied/calculated coordinate space; not road distance or travel time.

## 4. Weather model details

The weather model used 4,392 hourly observations and eight weather predictors: temperature, humidity, precipitation, wind speed, cloud cover, solar radiation, pressure, and visibility.

Model 2 uses corrected month-hour fixed effects and a 329-column full-rank design. Residual autocorrelation is severe. HAC standard errors were tested at lags 24, 48, and 168. HAC changes inference on uncertainty but does not remove the underlying autocorrelation.

## 5. Spatial model details

The Phase 5.6 primary spatial specification:
- Projected coordinates: EPSG:4326 to EPSG:32611.
- KNN k=8, symmetrized by union.
- 2,260 undirected/symmetrized neighbor links.
- One connected component, no islands.
- Row-standardized weights for the primary Moran analysis.
- 9,999 permutations for the primary log-energy global Moran result.
- Local Moran used 9,999 permutations, seed 42, and Benjamini–Hochberg FDR at 0.05.

Results are conditional on these choices. KNN sensitivity and Site 33 exclusion are documented in the statistical analysis.

## 6. Known data-quality and interpretation safeguards

- AFDC snapshot changes do not verify openings or closures.
- AFDC reporting coverage varies; missing equipment counts are not zero.
- CHARGED's 229 sites are virtual clusters, not necessarily physical stations.
- Six volume–duration mismatches at Site 138 were retained.
- Site metadata totals differ materially from hourly operational totals.
- Weather observations are shared by all sites for a given hour.
- Missing `preciptype` does not mean no precipitation.
- The distance matrix represents virtual-site proximity, not road-network travel.
- Correlations are not causal effects.
- Spatial proximity does not establish demand or accessibility.

## 7. Traceability labels

When maintaining this project, label each result as one of:
- **Source-validated:** reconciled against source tables and documented checks.
- **View-reconciled:** reconciled with a validated analytical view.
- **Notebook-output documented:** result is present in saved notebook output, but clean-kernel rerun not confirmed.
- **Historical documented:** result appears in consolidated findings, but original calculation provenance has not been inspected.
- **Pending:** calculation or reconciliation remains open.

Do not upgrade a result's status without new evidence.
