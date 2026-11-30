# Database Validation Results

## 1. Purpose

This document records the structural, referential-integrity, data-quality, and analytical-reconciliation checks performed during Phase 4: Database Engineering & SQL Analytics.

The purpose is to establish that:
- source tables were loaded and have the expected scale;
- database keys and relationships are enforced;
- analytical views preserve their intended grain;
- calculated metrics reconcile with their source data or previously validated exploratory analysis; and
- known data-quality limitations remain visible for downstream analysis.

This document records validation outcomes. It is not a substitute for the SQL scripts used to create the views or for the original source-dataset documentation.

## 2. Database inventory and loading checks

The database contains three schemas: `afdc`, `charged`, and `analytics`.

### 2.1 Source-table row counts

| Source table | Validated row count |
|---|---:|
| `afdc.station_snapshots` | 402,126 |
| `charged.sites` | 229 |
| `charged.chargers` | 506 |
| `charged.hourly_operations` | 1,005,768 |
| `charged.weather_hourly` | 4,392 |
| `charged.poi` | 42,782 |
| `charged.site_distances` | 52,441 |
| `charged.dataset_info` | 1 |

The eight source tables were loaded and inspected. Row/column checks, missing-value checks, key checks, index creation and verification, and PostgreSQL `ANALYZE` were completed.

### 2.2 Analytical-view inventory

Seven analytical views were created and validated:

| Schema | View | Expected grain |
|---|---|---|
| `analytics` | `vw_afdc_annual_inventory` | One row per snapshot year |
| `analytics` | `vw_afdc_state_inventory` | One row per snapshot year and state |
| `analytics` | `vw_afdc_station_details` | One row per station per snapshot |
| `analytics` | `vw_charged_site_performance` | One row per site |
| `analytics` | `vw_charged_temporal_patterns` | One row per temporal period |
| `analytics` | `vw_charged_weather_impact` | One row per hourly weather timestamp |
| `analytics` | `vw_charged_spatial_intelligence` | One row per site |

## 3. Database constraints and indexes

### 3.1 Primary keys

The following primary-key definitions were inspected and confirmed:

| Table | Primary key |
|---|---|
| `afdc.station_snapshots` | (`station_id`, `snapshot_year`) |
| `charged.sites` | `site_id` |
| `charged.chargers` | `charger_id` |
| `charged.hourly_operations` | (`site_id`, `timestamp`) |
| `charged.weather_hourly` | `timestamp` |
| `charged.site_distances` | (`site_id`, `neighbor_site_id`) |
| `charged.poi` | `poi_id` |
| `charged.dataset_info` | `info_id` |

### 3.2 Foreign keys

All five foreign-key constraints were inspected. Each constraint has `convalidated = true`.

| Constraint | Referencing column | Referenced column |
|---|---|---|
| `fk_chargers_site` | `charged.chargers.site_id` | `charged.sites.site_id` |
| `fk_hourly_operations_site` | `charged.hourly_operations.site_id` | `charged.sites.site_id` |
| `fk_hourly_operations_weather` | `charged.hourly_operations.timestamp` | `charged.weather_hourly.timestamp` |
| `fk_site_distances_neighbor` | `charged.site_distances.neighbor_site_id` | `charged.sites.site_id` |
| `fk_site_distances_site` | `charged.site_distances.site_id` | `charged.sites.site_id` |

**Validation result:** All five foreign keys are validated by PostgreSQL.

A prior information-schema inspection produced incorrectly matched/duplicated key-column output. The constraint definitions were subsequently checked using PostgreSQL catalog metadata (`pg_constraint`, `pg_attribute`, and ordered key-column expansion). The corrected catalog inspection is the authoritative result recorded above.

### 3.3 Indexes

The following indexes were created and verified:

| Table | Indexed columns |
|---|---|
| `afdc.station_snapshots` | (`state_code`, `snapshot_year`) |
| `charged.chargers` | (`site_id`) |
| `charged.hourly_operations` | (`site_id`, `timestamp`) |
| `charged.site_distances` | (`neighbor_site_id`) |

PostgreSQL `ANALYZE` was also run after loading/index preparation so the query planner could use refreshed table statistics.

## 4. AFDC validation

### 4.1 Source-level inventory checks

The AFDC source contains 402,126 station-snapshot records spanning 2020–2026.

Annual station counts recorded during EDA:

| Snapshot year | Station records |
|---:|---:|
| 2020 | 27,409 |
| 2021 | 31,895 |
| 2022 | 50,412 |
| 2023 | 57,798 |
| 2024 | 69,390 |
| 2025 | 80,684 |
| 2026 | 84,538 |

State-coded record coverage was checked against annual totals:

| Year | Annual total | State-coded total | Difference |
|---:|---:|---:|---:|
| 2023 | 57,798 | 57,797 | 1 |
| 2024 | 69,390 | 69,376 | 14 |

The other snapshot years matched their annual totals. These differences reflect records without a usable state code for the state-level aggregation and are retained as a known coverage limitation.

### 4.2 `analytics.vw_afdc_annual_inventory`

**Validation result: Passed.**

The annual inventory view was checked against the source table. Annual station counts, growth calculations, equipment totals, and equipment reporting counts reconciled with direct source aggregations.

Interpretation checks:
- the first available snapshot year has no previous-year comparison;
- equipment sums ignore NULL values;
- equipment reporting counts count non-NULL source values and therefore measure reporting coverage, not equipment quantity.

### 4.3 `analytics.vw_afdc_state_inventory`

**Validation result: Passed, with known state-code coverage exceptions.**

The state-level aggregation and state-share calculations were checked against the source data. State shares use the state-coded station total as their denominator. The 2023 and 2024 state-coded coverage differences are documented above.

State shares may have minor rounding differences because percentages are rounded to two decimal places.

### 4.4 `analytics.vw_afdc_station_details`

**Validation result: Passed.**

| Check | Result |
|---|---:|
| View row count | 402,126 |
| Unique (`station_id`, `snapshot_year`) combinations | 402,126 |
| Duplicate station-year combinations | 0 |
| Missing station IDs or snapshot years | 0 |
| Distinct station IDs across all snapshots | 123,615 |
| Snapshot years | 7 |
| Columns | 34 |

The view's station-year counts reconcile exactly with the source table for each snapshot year.

### 4.5 AFDC data-quality observations retained for downstream analysis

**ZIP/postal-code quality**

ZIP quality flags were profiled by snapshot year. The 2026 snapshot contains a notable increase in four-digit ZIP values (9,738 records flagged as leading-zero cases), alongside a small number of missing, placeholder/invalid, and review cases.

The cause of the 2026 pattern has not been established. It must remain documented as an unresolved source/data-quality anomaly rather than being attributed to a specific ingestion or formatting cause.

**Coordinates**

Coordinate-quality flags distinguish records within the screening envelope, outside the US screening envelope, and placeholder coordinate patterns. Being within the screening envelope does not prove coordinate accuracy.

Coordinate duplicates were observed in every snapshot year:

| Year | Duplicate coordinate groups | Records involved | Largest group |
|---:|---:|---:|---:|
| 2020 | 1,226 | 2,543 | 11 |
| 2021 | 1,317 | 2,707 | 11 |
| 2022 | 1,310 | 2,789 | 28 |
| 2023 | 1,206 | 2,650 | 30 |
| 2024 | 1,370 | 3,044 | 28 |
| 2025 | 1,455 | 3,216 | 28 |
| 2026 | 1,167 | 2,912 | 39 |

A 2026 sample inspection showed different station IDs sharing identical coordinates and addresses. Such cases may represent legitimate co-location. Coordinate duplication must not be treated as proof of duplicate station records, and records must not be removed automatically on that basis.

**Station retention**

For 2025–2026:
- retained station IDs: 67,201;
- newly recorded station IDs: 17,337;
- station IDs no longer present in the later snapshot: 13,483;
- retention rate: 83.29%.

A station ID disappearing from a subsequent snapshot does not establish a confirmed closure. It may also reflect changes in reporting, identifiers, or source coverage.

## 5. CHARGED validation

### 5.1 Source-level operational checks

`charged.hourly_operations` contains 1,005,768 records, covering:
- 229 sites;
- 4,392 unique hourly timestamps;
- 183 local calendar dates in Los Angeles;
- April 1, 2023 00:00 through September 30, 2023 23:00 in Los Angeles local time.

No missing values were found in the operational energy and duration fields during EDA. Temporal extraction must use `timestamp AT TIME ZONE 'America/Los_Angeles'`, because the source timestamps represent Los Angeles observations and the PostgreSQL session display timezone may differ.

### 5.2 `analytics.vw_charged_site_performance`

**Validation result: Passed.**

| Check | Result |
|---|---:|
| View row count | 229 |
| Unique site IDs | 229 |
| Duplicate site IDs | 0 |
| Missing site IDs | 0 |
| Missing site energy values | 0 |
| Total operational observations represented | 1,005,768 |
| Total observed energy | 7,164,856.795391508 kWh |
| Total observed duration | 1,031,101.564656039 hours |

Every site has 4,392 operational observations.

Energy concentration reconciled with EDA:

| Highest-energy sites | Share of network energy |
|---|---:|
| Top 5 | 18.32% |
| Top 10 | 27.44% |
| Top 20 | 38.77% |

Interpretation checks:
- `energy_per_charger_kwh` is cumulative observed energy per registered charger over the observation period, not utilization.
- source metadata `total_volume` is distinct from observed hourly energy. The metadata value (approximately 13.369 million in the source metadata) must not be substituted for the operational aggregate (approximately 7.165 million kWh).

### 5.3 `analytics.vw_charged_temporal_patterns`

**Validation result: Passed.**

The view contains 37 rows:
- 24 hourly groups;
- 7 weekday groups;
- 6 monthly groups.

Coverage checks:
- all 229 sites are represented in each temporal group;
- each hour-of-day contains 41,907 site-hour observations;
- weekday observation counts match the number of represented dates multiplied by 229 sites;
- weekday and monthly average daily energy metrics reconcile with prior EDA calculations.

The observed hourly average energy per site-hour ranged from approximately 9.6224 kWh at 02:00 to 5.0326 kWh at 18:00.

Monthly average daily network energy reconciled as follows:

| Month (2023) | Average daily network energy (kWh) |
|---|---:|
| April | 40,532.11 |
| May | 43,971.94 |
| June | 39,111.47 |
| July | 38,059.28 |
| August | 33,673.52 |
| September | 39,623.43 |

The view's local-time grouping uses `America/Los_Angeles`. Hourly and weekday groupings are patterns across the represented dates, not individual date-level records.

### 5.4 `analytics.vw_charged_weather_impact`

**Validation result: Passed.**

| Check | Result |
|---|---:|
| View row count | 4,392 |
| Unique timestamps | 4,392 |
| Represented local dates | 183 |
| Reporting sites per timestamp | 229 |
| Incomplete site-hour groups | 0 |
| Source operational energy | 7,164,856.795391508 kWh |
| View operational energy | 7,164,856.79539159 kWh |
| Source operational duration | 1,031,101.564656039 hours |
| View operational duration | 1,031,101.5646559766 hours |
| Operational observation count | 1,005,768 |

The small differences between source and view energy/duration totals are floating-point aggregation differences.

Weather field coverage:
- no missing values were found in temperature, precipitation, wind speed, or cloud cover;
- `preciptype` was missing for 4,321 of 4,392 timestamps;
- 71 timestamps had positive precipitation and 4,321 had zero precipitation.

The following weather/energy correlations reconciled with the prior EDA calculations:

| Weather variable | Pearson correlation with network energy |
|---|---:|
| Temperature | -0.524046 |
| Precipitation | -0.042631 |
| Wind speed | -0.521743 |
| Cloud cover | +0.237849 |

These are observational associations over the available six-month period. They do not demonstrate causal weather effects.

### 5.5 `analytics.vw_charged_spatial_intelligence`

**Validation result: Passed.**

| Check | Result |
|---|---:|
| View row count | 229 |
| Unique site IDs | 229 |
| Duplicate site IDs | 0 |
| Missing coordinates | 0 |
| Missing nearest-neighbor values | 0 |
| Invalid nearest-neighbor distances | 0 |
| Sites with chargers | 229 |
| Chargers represented | 506 |
| Unmatched chargers | 0 |

Spatial distance source checks:
- 52,441 site-distance records;
- 229 origin sites and 229 neighbor sites;
- 229 self-pairs and 52,212 non-self pairs;
- all origin-neighbor pairs unique;
- no missing or negative distances;
- no orphaned origin or neighbor site IDs;
- distances are symmetric across site pairs.

Nearest-neighbor distance summary:

| Metric | Distance |
|---|---:|
| Mean | 0.9562 km |
| Median | 0.6343 km |
| Minimum | 0.0820 km |
| Maximum | 7.0475 km |
| Standard deviation | 0.9558 km |

The largest nearest-neighbor distance was 7.0475 km for site 89, whose nearest neighbor is site 150. Site 89 has no other site within 5 km. Site 228's nearest neighbor is site 118 at 4.4407 km, with one neighbor within 5 km.

Interpretation limitation: geographic proximity alone does not establish charging demand, accessibility, capacity adequacy, or underserved status.

## 6. Validation summary

| Area | Result | Notes |
|---|---|---|
| Source loading and row counts | Passed | Eight source tables inspected |
| Primary keys | Passed | Definitions inspected for all eight source tables |
| Foreign keys | Passed | All five constraints have `convalidated = true` |
| Indexes | Passed | Four listed indexes verified |
| AFDC annual inventory view | Passed | Counts, growth, equipment sums, and reporting counts reconciled |
| AFDC state inventory view | Passed with coverage caveat | State-coded records differ from annual totals in 2023 and 2024 |
| AFDC station details view | Passed | 402,126 rows; no duplicate station-year keys |
| CHARGED site performance view | Passed | 229 sites; energy and duration totals reconciled |
| CHARGED temporal patterns view | Passed | 37 rows; temporal metrics reconciled |
| CHARGED weather impact view | Passed | 4,392 unique timestamps; totals and correlations reconciled |
| CHARGED spatial intelligence view | Passed | 229 sites; spatial integrity and neighbor metrics checked |
| AFDC ZIP quality | Known anomaly | 2026 leading-zero flag pattern remains unexplained |
| AFDC coordinate duplicates | Known characteristic requiring care | Some co-located stations may legitimately share coordinates |
| Station disappearance between snapshots | Interpretation limitation | Does not prove closure |

## 7. Outstanding caveats and downstream handling

1. **AFDC state coverage:** State-level percentages use only records with non-NULL `state_code`. Retain the annual-versus-state-coded count comparison when presenting state distributions.
2. **AFDC ZIP anomaly:** Investigate the 2026 ZIP-code pattern before relying on ZIP-level geographic analysis. Do not claim a root cause without additional evidence.
3. **AFDC coordinates:** Exclude or separately handle placeholder coordinates in spatial analysis. Do not automatically deduplicate stations based on shared coordinates.
4. **AFDC retention:** Describe station IDs absent from a later snapshot as disappeared from the snapshot, not confirmed closures.
5. **CHARGED metadata versus observations:** Keep source metadata totals separate from operational aggregates calculated from hourly records.
6. **CHARGED temporal analysis:** Use `America/Los_Angeles` for local date, weekday, and hour dimensions.
7. **CHARGED weather analysis:** Describe relationships as observational associations, not causal effects.
8. **CHARGED spatial analysis:** Do not label locations underserved without demand, population, traffic, capacity, and broader infrastructure evidence.
9. **Measurement definitions:** Where source codebooks are needed to establish exact units or coded-value meanings, consult the original dataset documentation rather than inferring from column names.

## 8. Phase 4 validation conclusion

The eight source tables and seven analytical views have undergone structural and analytical validation. Primary-key definitions were inspected, all five foreign keys are validated, indexes were verified, and analytical-view grains and principal metrics were checked against source data or previously validated EDA results.

The database and analytical views are ready to support the next project phase, subject to the data-quality and interpretation caveats documented above. Phase 5 business analysis has not been performed as part of these database validation checks.
