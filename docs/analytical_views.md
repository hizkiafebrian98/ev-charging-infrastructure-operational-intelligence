# Analytical SQL Views

## Project: EV Charging Infrastructure & Operational Intelligence

This document describes the analytical views created in the PostgreSQL `analytics` schema.

The views provide a reusable analytical layer between the raw source tables and downstream analysis, reporting, and visualization.

---

## 1. AFDC analytical views

### 1.1 `analytics.vw_afdc_annual_inventory`

**Purpose:** Analyze the annual development of US alternative fuel and EV charging infrastructure.

**Grain:** One row per snapshot year.

**Source:**
- `afdc.station_snapshots`

**Key metrics:**
- Annual station count
- Previous year's station count
- Net annual change
- Year-over-year growth rate
- EVSE equipment totals
- Equipment reporting counts

**Analytical applications:**
- Infrastructure growth trends
- Annual expansion comparisons
- Equipment availability trends

**Validation:**
- Annual station counts reconcile with the source table.
- Year-over-year changes and growth rates were checked against the underlying annual counts.
- Equipment totals and reporting counts were reconciled with the source.

### 1.2 `analytics.vw_afdc_state_inventory`

**Purpose:** Examine the geographic distribution of EV charging infrastructure across US states and territories.

**Grain:** One row per snapshot year and state code.

**Source:**
- `afdc.station_snapshots`

**Key metrics:**
- Station count by state and year
- State share of annual inventory

**Analytical applications:**
- State-level infrastructure comparisons
- Geographic concentration
- Changes in state-level infrastructure distribution

**Validation:**
- Aggregated state counts were checked against annual source totals.
- State shares were validated.
- Missing and nonstandard state-code records were identified and documented rather than silently discarded.

**Known data-quality considerations:**
- One record in 2023 and 14 records in 2024 lack standard state codes.
- State-level percentages may have minor rounding differences.

### 1.3 `analytics.vw_afdc_station_details`

**Purpose:** Provide a curated station-level dataset for infrastructure, access, equipment, and geographic analysis.

**Grain:** One row per station per snapshot year.

**Source:**
- `afdc.station_snapshots`

**Key attributes:**
- Station identifier and snapshot year
- Station location and geographic information
- Access status
- EVSE equipment levels
- Connector information
- Network information
- Relevant data-quality attributes

**Analytical applications:**
- Station-level infrastructure profiling
- Equipment and connector distribution
- Public versus private access analysis
- Station retention and appearance across snapshots
- Geographic data-quality investigation

**Validation:**
- 402,126 rows.
- 402,126 unique station-year combinations.
- Zero duplicate station-year combinations.
- Zero missing station IDs or snapshot years.
- 123,615 distinct station IDs across seven snapshot years.
- Source-to-view annual record counts reconcile exactly.

---

## 2. CHARGED analytical views

### 2.1 `analytics.vw_charged_site_performance`

**Purpose:** Analyze site-level charging infrastructure and operational performance.

**Grain:** One row per charging site.

**Sources:**
- `charged.sites`
- `charged.chargers`
- `charged.hourly_operations`

**Key metrics:**
- Actual charger count
- Metadata charger count
- Observation count
- Total energy consumption
- Total charging duration
- Average energy per observation
- Average duration per observation
- Average energy and service prices
- Energy per charger
- Energy rank
- Share of network energy

**Analytical applications:**
- Site performance comparisons
- Charging energy concentration
- Charger count versus energy analysis
- Operational performance ranking

**Validation:**
- 229 rows and 229 unique site IDs.
- No duplicate or missing site IDs.
- No missing site energy totals.
- 1,005,768 operational observations represented.
- Total energy and duration reconcile with the source operations table.
- Top-five, top-ten, and top-twenty energy concentration metrics reconcile with EDA.

**Important interpretation:**

Energy per charger represents cumulative energy per registered charger over the observation period. It is not a charger utilization rate.

Actual charger counts and metadata charger counts are retained separately.

### 2.2 `analytics.vw_charged_temporal_patterns`

**Purpose:** Analyze hourly, weekday, and monthly charging patterns.

**Grain:** One row per temporal period.

**Source:**
- `charged.hourly_operations`

**Key dimensions:**
- Hour of day
- ISO weekday
- Calendar month

**Key metrics:**
- Observation count
- Active site count
- Active day count
- Total energy
- Total duration
- Average energy per observation
- Average duration per observation
- Average daily network energy

**Analytical applications:**
- Intraday charging patterns
- Weekday comparisons
- Monthly energy trends
- Temporal variation in charging operations

**Validation:**
- 37 rows in total.
- 24 hourly records.
- 7 weekday records.
- 6 monthly records.
- All 229 sites represented in each temporal group.
- Weekday and monthly average daily energy metrics reconcile with previous EDA results.
- Hourly averages reproduce previous EDA results.

**Important interpretation:**

All temporal dimensions use `America/Los_Angeles` local time. This is necessary because the dataset represents charging operations in Los Angeles.

### 2.3 `analytics.vw_charged_weather_impact`

**Purpose:** Examine associations between hourly weather conditions and network-wide charging operations.

**Grain:** One row per hourly weather observation.

**Sources:**
- `charged.weather_hourly`
- `charged.hourly_operations`

**Key weather attributes:**
- Temperature
- Feels-like temperature
- Humidity
- Dew point
- Precipitation
- Snow
- Wind speed and direction
- Wind gust
- Pressure
- Visibility
- Cloud cover
- Solar radiation and energy
- UV index
- Weather conditions

**Key operational metrics:**
- Observation count
- Reporting site count
- Total energy
- Total duration
- Average energy per site-hour observation
- Average duration per site-hour observation
- Average energy and service prices

**Analytical applications:**
- Weather and charging-energy correlation
- Precipitation comparisons
- Temperature and wind-speed associations
- Weather-related operational pattern exploration

**Validation:**
- 4,392 rows and 4,392 unique timestamps.
- 183 local calendar dates.
- All 229 sites represented at every timestamp.
- No incomplete site-hours.
- Energy and duration totals reconcile with the source operations table.
- Weather completeness checks passed for temperature, precipitation, wind speed, and cloud cover.
- Missing precipitation-type values were preserved.
- Correlations reconcile with previous EDA results.

**Important interpretation:**

The weather relationships are observational correlations. They do not establish causal effects.

### 2.4 `analytics.vw_charged_spatial_intelligence`

**Purpose:** Combine site geography, spatial proximity, infrastructure, and operational performance.

**Grain:** One row per charging site.

**Sources:**
- `charged.sites`
- `charged.site_distances`
- `analytics.vw_charged_site_performance`

**Key spatial metrics:**
- Nearest neighboring site
- Nearest-neighbor distance
- Average distance to neighboring sites
- Minimum and maximum neighbor distance
- Standard deviation of neighbor distances
- Neighbor counts within 1 km, 2 km, and 5 km

**Operational attributes:**
- Charger counts
- Total energy
- Total duration
- Energy per charger
- Energy rank
- Network energy share

**Analytical applications:**
- Geographic distribution
- Spatial isolation
- Local charging-site density
- Geographic and operational performance comparisons

**Validation:**
- 229 rows and 229 unique site IDs.
- No duplicate site records.
- No missing coordinates.
- No missing nearest-neighbor records.
- Distance table contains 52,441 unique origin-neighbor pairs.
- Distance symmetry validation passed.
- Self-pairs were excluded from nearest-neighbor calculations.
- Nearest-neighbor metrics reconcile with previous EDA results.

**Important interpretation:**

Spatial isolation within this dataset does not necessarily indicate an underserved area. Population, traffic, demand, and external infrastructure data would be required for stronger accessibility conclusions.

---

## 3. Analytical view inventory

| View | Schema | Grain | Validated |
|---|---|---|---|
| `vw_afdc_annual_inventory` | AFDC | Year | Yes |
| `vw_afdc_state_inventory` | AFDC | Year-state | Yes |
| `vw_afdc_station_details` | AFDC | Station-year | Yes |
| `vw_charged_site_performance` | CHARGED | Site | Yes |
| `vw_charged_temporal_patterns` | CHARGED | Temporal period | Yes |
| `vw_charged_weather_impact` | CHARGED | Hourly timestamp | Yes |
| `vw_charged_spatial_intelligence` | CHARGED | Site | Yes |

**Total analytical views: 7**

All seven views have undergone structural and relevant metric validation against their source data and previous EDA results.

---

## 4. Design principles

The analytical layer follows these principles:

1. Preserve raw source tables.
2. Define and document the grain of every analytical view.
3. Aggregate data before joining when necessary to prevent duplication.
4. Validate row counts, uniqueness, and source reconciliation.
5. Preserve questionable or missing source values rather than silently modifying them.
6. Use local time for location-specific temporal analysis.
7. Distinguish descriptive findings and correlations from causal conclusions.
8. Keep source metadata separate from independently calculated operational metrics.