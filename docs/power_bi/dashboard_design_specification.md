# Power BI Dashboard Design Specification

## 1. Purpose

This document describes the Power BI dashboard developed for the EV Charging Infrastructure & Operational Intelligence project.

The dashboard presents validated analytical outputs from seven PostgreSQL analytical views. It provides separate reporting experiences for the US-wide AFDC infrastructure inventory and the Los Angeles CHARGED operational dataset.

The report is designed to communicate infrastructure trends, geographic distribution, site-level operational performance, temporal patterns, and observational weather associations.

## 2. Report Artifact

| Attribute | Value |
|---|---|
| Report file | `AFDC_CHARGED_Dashboard.pbix` |
| Repository directory | `powerbi/` |
| Power BI mode | Import |
| Canvas format | 16:9 |
| Data source | PostgreSQL analytical views |
| Report pages | 4 |

The original analytical/model PBIX is retained separately as `AFDC_CHARGED_Analytics.pbix`. The dashboard PBIX is a separate copy developed for report presentation.

## 3. Data Model Dependencies

The dashboard uses the semantic model documented in:

- `data_model.md`
- `dax_measure_catalog.md`
- `model_validation.md`

Seven analytical views are imported from PostgreSQL:

### AFDC
- `analytics.vw_afdc_annual_inventory`
- `analytics.vw_afdc_state_inventory`
- `analytics.vw_afdc_station_details`

### CHARGED
- `analytics.vw_charged_site_performance`
- `analytics.vw_charged_temporal_patterns`
- `analytics.vw_charged_weather_impact`
- `analytics.vw_charged_spatial_intelligence`

The report retains the deliberate separation between AFDC and CHARGED analytical domains.

The multi-grain temporal-pattern view remains disconnected from the date dimension by design. Its hourly, weekly, and monthly records represent different aggregation grains and must not be combined.

## 4. Dashboard Page Architecture

The report contains four pages.

### 4.1 AFDC - National Trends

**Purpose:** Present national EV charging infrastructure growth and equipment composition from 2020 through 2026.

**Title:** U.S. EV Charging Infrastructure

**Subtitle:** National infrastructure growth and equipment composition | 2020–2026

**Slicer:**
- `DimYear[snapshot_year]`
- Dropdown selection
- Default selection: 2026

The year slicer filters the KPI cards. Annual trend charts retain all seven years to preserve historical context.

**KPI cards:**

| KPI | Measure | Validated 2026 value |
|---|---|---:|
| Total Charging Stations | `AFDC Station Count` | 84,538 |
| YoY Growth | `AFDC YoY Growth (%)` | 4.78% |
| Net New Stations | `AFDC Net Station Change` | 3,854 |

**Visuals:**

1. Annual station growth — line chart displaying station counts for 2020–2026.
2. EVSE equipment growth — stacked column chart displaying Level 1, Level 2, and DC Fast EVSE counts.
3. EVSE equipment composition — 100% stacked column chart displaying the percentage composition of the three equipment categories.

**Validated equipment counts:**

| Year | Level 1 | Level 2 | DC Fast |
|---:|---:|---:|---:|
| 2020 | 2,765 | 71,116 | 12,850 |
| 2021 | 2,613 | 88,475 | 17,458 |
| 2022 | 3,376 | 103,928 | 22,236 |
| 2023 | 3,073 | 118,559 | 29,164 |
| 2024 | 3,023 | 144,826 | 39,859 |
| 2025 | 2,839 | 177,907 | 52,995 |
| 2026 | 3,024 | 198,419 | 70,340 |

In 2026, equipment composition was approximately:
- Level 1: 1.11%
- Level 2: 73.01%
- DC Fast: 25.88%

The DC Fast share increased from 14.82% in 2020 to 25.88% in 2026.

**Interaction decision:**
The year slicer does not filter the two annual trend charts. This preserves the full 2020–2026 historical comparison while allowing the KPI cards to reflect the selected year.

### 4.2 AFDC - State Distribution

**Purpose:** Compare state-level charging station inventory and geographic distribution.

**Title:** U.S. EV Charging Infrastructure by State

**Subtitle:** Geographic distribution and state-level comparison | 2020–2026

**Slicer:**
- `DimYear[snapshot_year]`
- Dropdown selection
- Default selection: 2026

Unlike Page 1, the year slicer filters all visuals on this page.

**KPI cards:**

| KPI | Measure | Validated 2026 value |
|---|---|---:|
| National State-Coded Stations | `AFDC National State-Coded Station Count` | 84,538 |
| Selected State Stations | `AFDC State Station Count` | Depends on state selection |
| State Inventory Share | `AFDC State Inventory Share (%)` | Depends on state selection |

California validation:
- Station count: 20,356
- State inventory share: approximately 24.08%

**Visuals:**

1. Shape Map — US state geographic distribution, using `state` as location and `AFDC State Station Count` for color saturation.
2. Top 10 States by Charging Station Inventory — clustered bar chart with a Top N visual filter.
3. State Inventory Details — table containing state, state code, station count, inventory share, and station rank.

**Interaction behavior:**
- Year selection filters the map, ranking chart, table, and KPI cards.
- State selection on the map filters the other state-level visuals.
- The Top 10 chart and state inventory table respond to state selection.

The national state-coded station count is distinct from the selected-state count. State shares may total approximately 100%, with small differences due to rounding.

### 4.3 CHARGED - Network Performance

**Purpose:** Present site-level charging performance and energy concentration across the Los Angeles operational network.

**Title:** LA EV Charging Network Performance

**Subtitle:** Charging energy, network activity, and site-level performance | April–September 2023

The site performance view aggregates the full observation period. A date slicer is intentionally not used on this page because the site-level performance view is not date-grained.

**KPI cards:**

| KPI | Validated value |
|---|---:|
| Total Energy | 7,164,856.80 kWh |
| Total Charging Duration | 1,031,101.57 hours |
| Total Sites | 229 |
| Active Sites | 224 |
| Zero Activity Sites | 5 |
| Top 10 Sites Energy Share | 27.44% |

**Visuals:**

1. Top 10 Charging Sites by Energy Consumption — clustered bar chart.
2. Site Performance Details — table with site ID, total energy, charging duration, average energy per site, and average charging power.
3. Bottom 10 Charging Sites by Energy Consumption — clustered bar chart.
4. Top 10 Sites Energy Share — KPI card.

Site 33 is the highest-energy site:
- Total energy: approximately 623,872.47 kWh
- Share of network energy: approximately 8.71%
- Registered chargers: 3

The five zero-activity sites are 128, 143, 155, 156, and 178.

The Top 10 sites account for 27.44% of total network energy.

**Interpretation safeguard:**
Energy per registered charger is not a direct utilization measure. The 229 sites are DBSCAN-generated virtual sites and should not automatically be interpreted as independently verified physical charging stations.

### 4.4 CHARGED Temporal & Weather Analysis

**Purpose:** Present temporal charging patterns and explore observational associations between weather conditions and charging activity.

**Title:** LA EV Charging — Temporal & Weather Analysis

**Subtitle:** Charging activity patterns and weather associations | April–September 2023

**Date slicer:**
- `analytics.vw_charged_weather_impact[local_date]`
- Between slicer
- Default range: April 1–September 30, 2023

The date slicer filters weather-related visuals through the date dimension. The temporal-pattern view remains disconnected, so its monthly chart is not affected by this slicer.

**Temporal grain configuration:**
The page-level temporal grain filter is set to `monthly` for the monthly temporal measures and chart. The temporal-pattern view contains hourly, weekly, and monthly grains. Its measures depend on the selected grain.

**KPI cards:**

| KPI | Measure | Validated value |
|---|---|---:|
| Average Daily Network Energy | `CHARGED Temporal Avg Daily Network Energy (kWh)` | 39,152.22 kWh |
| Active Days | `CHARGED Temporal Active Days` | 183 |
| Charging Observations | `CHARGED Temporal Observation Count` | 1,005,768 |

Charging observations represent site-hour observations, not individual charging transactions.

**Visuals:**

1. Monthly Network Energy Consumption — line chart with six monthly points, April–September 2023.
2. Average Charging Energy per Site by Day of Week — clustered column chart using weekday labels and average energy per site.
3. Average Charging Energy per Site by Hour — line chart covering local hours 0–23.
4. Average Charging Energy per Site: Precipitation vs. No Precipitation — clustered column chart.
5. Temperature vs. Average Charging Energy per Site — scatter chart with a linear trend line.

**Validated observations:**

Average daily network energy by month:

| Month | Average daily network energy |
|---|---:|
| April | 40,532.11 kWh |
| May | 43,971.94 kWh |
| June | 39,111.47 kWh |
| July | 38,059.28 kWh |
| August | 33,673.52 kWh |
| September | 39,623.43 kWh |

Weather comparison:
- Precipitation observations: average energy per site 7.65 kWh.
- No-precipitation observations: average energy per site 7.12 kWh.

There were 71 precipitation observations and 4,321 non-precipitation observations out of 4,392 weather records.

The precipitation comparison uses weather-record observations as its grouping basis. It does not use 1,005,768 charging observations as the denominator.

The temperature scatter plot displays an exploratory negative association between temperature and average charging energy per site. The trend line is descriptive and does not establish causality.

**Interaction behavior:**
The date slicer filters the weekday, hourly, precipitation, and temperature visuals. The monthly temporal chart remains unchanged because the temporal-pattern view is intentionally disconnected from the date dimension.

## 5. Navigation

A Power BI Page navigator is present on all four pages.

The navigator allows movement between:
- AFDC - National Trends
- AFDC - State Distribution
- CHARGED - Network Performance
- CHARGED Temporal & Weather Analysis

Navigation was tested in Power BI Desktop using Ctrl+Click while in report editing mode.

## 6. Analytical and Interpretation Safeguards

The following safeguards apply throughout the dashboard:

1. AFDC and CHARGED represent different datasets and populations. They must not be treated as one unified geographic or operational network.
2. AFDC annual station counts are snapshot counts. Do not sum annual snapshots across years as unique stations.
3. EVSE equipment counts and station counts are different metrics.
4. AFDC equipment-category reporting counts may overlap by station.
5. Missing EVSE counts are not confirmed zero-equipment values.
6. CHARGED hourly observations are site-hour records, not individual charging transactions.
7. The 229 CHARGED sites are DBSCAN-generated virtual sites.
8. Energy per registered charger is not a direct utilization measure.
9. Weather relationships are observational, not causal.
10. Weather-variable units remain unconfirmed from authoritative source metadata.
11. Spatial proximity does not establish accessibility, capacity adequacy, unmet demand, or underserved status.
12. Temporal totals across hourly, weekly, and monthly grains must not be combined.

## 7. Validation and Quality Assurance

The dashboard was reviewed page by page.

### Page 1
- Confirmed 2026 KPI values.
- Confirmed all seven annual station-count values.
- Confirmed all seven years of equipment counts.
- Confirmed 2026 equipment composition percentages.
- Confirmed annual trend charts remain unaffected by the year slicer.

### Page 2
- Confirmed national state-coded count of 84,538 for 2026.
- Confirmed California station count of 20,356.
- Confirmed California inventory share of approximately 24.08%.
- Confirmed Top 10 state ranking and map/table interactions.

### Page 3
- Confirmed network energy, duration, site counts, and activity counts.
- Confirmed Site 33 appears first in the Top 10 ranking.
- Confirmed Top 10 energy share of 27.44%.
- Confirmed table sorting and Bottom 10 site results.

### Page 4
- Confirmed date range April 1–September 30, 2023.
- Confirmed temporal KPI values.
- Confirmed six monthly observations in chronological order.
- Confirmed Monday–Sunday weekday order.
- Confirmed 24 hourly values in chronological order.
- Confirmed both precipitation categories and their displayed averages.
- Confirmed temperature scatter chart and linear trend line.
- Confirmed date slicer interactions with weather visuals and the independence of the monthly temporal chart.

### Navigation
- Confirmed all four Page navigator buttons switch to their corresponding pages.

These checks constitute the Phase 7 dashboard review. Broader technical reproducibility and final portfolio QA remain part of subsequent project phases.

## 8. Files

| File | Purpose |
|---|---|
| `powerbi/AFDC_CHARGED_Analytics.pbix` | Phase 6 analytical model and DAX artifact |
| `powerbi/AFDC_CHARGED_Dashboard.pbix` | Phase 7 dashboard artifact |
| `docs/power_bi/data_model.md` | Semantic model documentation |
| `docs/power_bi/dax_measure_catalog.md` | DAX measure definitions |
| `docs/power_bi/model_validation.md` | Model validation |
| `docs/power_bi/phase_summary.md` | Power BI phase completion summary |
| `docs/power_bi/dashboard_design_specification.md` | Dashboard design and implementation specification |

## 9. Phase Status

Phase 7 — Power BI Dashboard Development is complete from a dashboard construction and report-level validation perspective.

Next phase: Phase 8 — Business Insights & Recommendations.

The next phase will translate validated analytical results into evidence-based insights and operational recommendations, clearly distinguishing findings, interpretation, limitations, and recommendations.
'@ | Set-Content -Encoding utf8 docs\power_bi\dashboard_design_specification.md