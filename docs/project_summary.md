# EV Charging Infrastructure & Operational Intelligence

## 1. Project overview

This project builds an analytical foundation for examining electric vehicle (EV) charging infrastructure from two complementary perspectives:

1. **Infrastructure inventory:** How the recorded US charging-station network has changed over time and how stations are distributed geographically and operationally.
2. **Charging-network operations:** How a Los Angeles charging network performs across sites and how observed charging activity varies by time, weather conditions, and spatial proximity.

The project combines data exploration, data-quality assessment, PostgreSQL database engineering, and reusable SQL analytical views. The resulting database is intended to support the next stages of statistical analysis, BI modelling, dashboard development, and evidence-based recommendations.

## 2. Project objectives

The project is designed to:

- examine changes in EV charging-station inventory across annual AFDC snapshots;
- assess state-level inventory distribution, equipment mix, access characteristics, and station attributes;
- profile the quality and completeness of station identifiers, addresses, dates, state codes, ZIP codes, and coordinates;
- analyze charging-site operational energy, duration, charger counts, and pricing;
- identify temporal patterns in charging activity by hour, weekday, and month;
- explore observational relationships between weather conditions and charging activity;
- measure site proximity and local spatial density within the CHARGED network;
- create a structured PostgreSQL database and validated analytical views for reproducible downstream analysis.

The project does not assume that the two datasets describe the same geographic or operational population. AFDC provides a US-wide inventory snapshot series, while CHARGED provides a six-month Los Angeles operational dataset.

## 3. Data sources

### 3.1 Alternative Fuels Data Center (AFDC)

**Role:** US charging-infrastructure inventory and station attributes.

The AFDC source table contains 402,126 station-snapshot records spanning 2020–2026.

| Attribute | Description |
|---|---|
| Database table | `afdc.station_snapshots` |
| Records | 402,126 |
| Snapshot years | 2020–2026 |
| Grain | One station per snapshot year |
| Primary key | (`station_id`, `snapshot_year`) |

The table includes station identifiers, names, addresses, state and ZIP information, station status, access classifications, EVSE counts, charging networks, connector types, pricing, ownership, facility attributes, coordinates, dates, and data-quality flags.

Raw source fields are retained where relevant alongside parsed or standardized fields. Quality flags support downstream decisions about ZIP codes, dates, state codes, and coordinates.

### 3.2 CHARGED

**Role:** Site-level charging operations, weather, and spatial relationships for Los Angeles.

| Source table | Rows | Grain |
|---|---:|---|
| `charged.sites` | 229 | One row per site |
| `charged.chargers` | 506 | One row per charger |
| `charged.hourly_operations` | 1,005,768 | One row per site and timestamp |
| `charged.weather_hourly` | 4,392 | One row per timestamp |
| `charged.poi` | 42,782 | One row per point of interest |
| `charged.site_distances` | 52,441 | One row per origin-site and neighbor-site pair |
| `charged.dataset_info` | 1 | One dataset metadata record |

The operational data covers April 1 through September 30, 2023 in Los Angeles local time, representing 183 local calendar dates and 229 sites.

The operational table includes energy volume, duration, and energy/service prices. Weather observations provide hourly meteorological measurements. The distance table provides pairwise distances between sites.

## 4. Database architecture

The PostgreSQL database is organized into three schemas:

| Schema | Role |
|---|---|
| `afdc` | AFDC station-snapshot source data |
| `charged` | CHARGED source data |
| `analytics` | Curated analytical views |

Eight source tables were loaded. Seven analytical views were created:

**AFDC views**
- `analytics.vw_afdc_annual_inventory`
- `analytics.vw_afdc_state_inventory`
- `analytics.vw_afdc_station_details`

**CHARGED views**
- `analytics.vw_charged_site_performance`
- `analytics.vw_charged_temporal_patterns`
- `analytics.vw_charged_weather_impact`
- `analytics.vw_charged_spatial_intelligence`

Primary keys were inspected for all eight source tables. Five foreign-key constraints were inspected and confirmed as validated by PostgreSQL. Four additional indexes were created and verified for selected state/year, site, operational timestamp, and neighbor-site access patterns. PostgreSQL `ANALYZE` was run after loading and index preparation.

The analytical views preserve defined grains and aggregate data before joining where necessary to avoid unintended row multiplication.

## 5. Analytical work completed

### 5.1 AFDC inventory and infrastructure exploration

The AFDC analysis examined annual station counts, year-over-year changes, state distributions, access classifications, equipment profiles, connector prevalence, station retention, and data quality.

Selected inventory observations:

| Year | Station records | Net change | Year-over-year growth |
|---:|---:|---:|---:|
| 2020 | 27,409 | — | — |
| 2021 | 31,895 | 4,486 | 16.37% |
| 2022 | 50,412 | 18,517 | 58.06% |
| 2023 | 57,798 | 7,386 | 14.65% |
| 2024 | 69,390 | 11,592 | 20.06% |
| 2025 | 80,684 | 11,294 | 16.28% |
| 2026 | 84,538 | 3,854 | 4.78% |

In the 2026 snapshot, California accounted for 20,356 records, or 24.08% of the annual inventory. The next largest state counts were New York (5,474), Florida (4,560), Massachusetts (4,319), and Texas (4,142).

The 2026 equipment profile was dominated by Level 2-only stations (68,835; 81.42%), followed by DC Fast-only stations (13,421; 15.88%). These are station equipment profiles, not shares of all EVSE units.

For the 2025–2026 station-ID comparison:
- 67,201 IDs were retained;
- 17,337 IDs were newly recorded;
- 13,483 IDs were no longer present in the later snapshot;
- the calculated retention rate was 83.29%.

A station ID absent from a later snapshot is not necessarily a confirmed closure.

### 5.2 CHARGED site performance

The site performance analysis aggregated hourly operations by site and combined the results with site and charger information.

Validated network-wide operational totals:
- 1,005,768 operational observations;
- 7,164,856.795 kWh of observed energy;
- 1,031,101.565 hours of observed duration.

Energy concentration across sites:
- top 5 sites: 18.32% of network energy;
- top 10 sites: 27.44%;
- top 20 sites: 38.77%.

The Pearson correlation between charger count and total site energy was approximately 0.442, while the Spearman correlation was approximately 0.748. These describe association in this dataset and do not establish that charger count causes higher energy consumption.

Energy per registered charger is calculated as cumulative observed energy divided by registered charger count over the observation period. It is not a direct utilization measure.

### 5.3 CHARGED temporal patterns

Temporal analysis used `America/Los_Angeles` to derive local hour, weekday, date, and month.

The hourly average energy per site-hour observation ranged from approximately:
- 9.62 kWh at 02:00;
- 5.03 kWh at 18:00.

Average daily network energy varied across the six months:

| Month | Average daily network energy |
|---|---:|
| April 2023 | 40,532.11 kWh |
| May 2023 | 43,971.94 kWh |
| June 2023 | 39,111.47 kWh |
| July 2023 | 38,059.28 kWh |
| August 2023 | 33,673.52 kWh |
| September 2023 | 39,623.43 kWh |

These patterns describe the available six-month period and should not be generalized to a full year without additional data.

### 5.4 CHARGED weather associations

Weather observations and network-level hourly operations were joined at their original hourly timestamps after operations were aggregated across sites.

Pearson correlations between weather variables and network energy were:

| Weather variable | Pearson correlation |
|---|---:|
| Temperature | -0.5240 |
| Precipitation | -0.0426 |
| Wind speed | -0.5217 |
| Cloud cover | +0.2378 |

These are observational correlations. They do not establish causal weather effects, and the analysis covers only April–September 2023.

### 5.5 CHARGED spatial proximity

The spatial analysis examined pairwise distances among 229 sites. Self-pairs were excluded from nearest-neighbor and neighbor-density calculations.

Nearest-neighbor distance summary:
- mean: 0.9562 km;
- median: 0.6343 km;
- minimum: 0.0820 km;
- maximum: 7.0475 km.

Site 89 had the largest nearest-neighbor distance at 7.0475 km, with site 150 as its nearest neighbor. This is a geographic proximity observation, not proof of an underserved area or unmet charging demand.

## 6. Data quality and interpretation considerations

The project retains data-quality flags and documents limitations rather than treating every source value as equally reliable.

### AFDC

- State-coded records do not fully match annual station totals in 2023 and 2024: differences are one record in 2023 and 14 records in 2024.
- The 2026 ZIP-code quality profile contains 9,738 records flagged as leading-zero cases. The cause has not been established.
- Coordinate duplicates occur in every snapshot year. Sample inspection showed distinct station IDs sharing identical coordinates and addresses, which may represent legitimate co-location.
- Being inside a geographic screening envelope does not establish coordinate accuracy.
- Station IDs disappearing between snapshots do not prove station closures.

### CHARGED

- PostgreSQL may display `timestamptz` values in the session timezone. All temporal dimensions must be derived using `America/Los_Angeles`.
- Site metadata totals are distinct from operational totals aggregated from hourly observations.
- Weather relationships are observational and should not be described causally.
- Spatial proximity does not establish demand, accessibility, capacity adequacy, or underserved status.
- `charged.poi` and `charged.dataset_info` are loaded source tables but are not direct inputs to the current seven analytical views.

## 7. Validation and reproducibility

The source tables and analytical views underwent structural and analytical validation.

Validation covered:
- source row counts and column metadata;
- primary-key definitions and foreign-key validation;
- index creation and verification;
- analytical-view row counts, grain, and uniqueness;
- source-to-view reconciliation of important counts and totals;
- temporal coverage and local-time handling;
- weather timestamp coverage and operational aggregation;
- spatial pair integrity and nearest-neighbor metrics.

All seven analytical views passed their relevant structural and metric validation checks. Known data-quality exceptions and interpretation limitations are recorded in `docs/sql/validation_results.md`.

## 8. Repository documentation and SQL assets

The project documentation is organized as follows:

```text
docs/
├── data_dictionary.md
├── database_architecture.md
├── project_summary.md
├── eda/
│   ├── afdc_inventory_findings.md
│   ├── charged_temporal_findings.md
│   ├── charged_site_performance.md
│   ├── charged_weather_findings.md
│   └── charged_spatial_findings.md
└── sql/
    ├── analytical_views.md
    └── validation_results.md

sql/
└── analytics/
    ├── 01_create_afdc_views.sql
    └── 02_create_charged_views.sql
```

The EDA and SQL documentation files listed in this structure are planned/previously drafted project artifacts; confirm that each has been saved to the repository before treating the repository checklist as fully complete.

## 9. Project status and next phases

| Phase | Description | Status |
|---:|---|---|
| 0 | Initialization and environment setup | Complete |
| 1 | Data acquisition and source assessment | Complete |
| 2 | Exploratory data analysis | Complete |
| 3 | Data quality, cleaning, and ETL preparation | Complete |
| 4 | Database engineering and SQL analytics | Complete |
| 5 | Statistical and business analysis | Complete; clean-kernel rerun of notebook 07 remains unconfirmed |
| 6 | Power BI data modelling and DAX | Core modelling and DAX work complete; documentation and Git closure in progress |
| 7 | Power BI dashboard development | Next |
| 8 | Business insights and recommendations | Pending |
| 9 | QA and reproducibility | Pending |
| 10 | Documentation and portfolio publication | Pending |

### Phase 6 — Power BI Data Modelling and DAX

Completed:
- Connected Power BI Desktop to PostgreSQL and imported all seven analytical views in Import mode.
- Created `DimYear`, `DimSite`, and `DimDate`.
- Established deliberate AFDC, CHARGED site-level, and CHARGED weather relationships.
- Kept the multi-grain temporal-pattern view disconnected by design.
- Developed AFDC, CHARGED site-performance, temporal, and weather DAX measures.
- Reconciled key metrics against PostgreSQL and other analytical views.
- Validated monthly weather-record counts for April–September 2023.
- Corrected precipitation percentages to use 4,392 weather records as the denominator.
- Organized weather measures in the `CHARGED - Weather Impact` display folder.

Key validated CHARGED metrics: 7,164,856.795 kWh total energy; 1,031,101.565 hours total duration; 1,005,768 charging observations; 4,392 weather records; and 71 rain observations (1.6166% of weather records).

The PBIX file's repository path and final save/push status must be confirmed before claiming that the report artifact has been published. Weather-variable units also remain to be confirmed from authoritative source documentation.

### Phase 7 — Power BI Dashboard Development
Design report pages around validated analytical questions; build KPI, trend, geographic, and site-comparison visuals; add appropriate slicers and interactions; validate report-level interpretation.

### Phase 8 — Business Insights and Recommendations
Translate validated findings into operationally relevant insights; distinguish evidence, interpretation, and recommendations; state limitations and additional data needed.

### Phase 9 — QA and Reproducibility
Rerun SQL and analytical checks; validate dashboard outputs against source queries; document execution steps and dependencies.

### Phase 10 — Documentation and Portfolio Publication
Finalize the README and project narrative; organize SQL, notebooks, documentation, and selected visual outputs; prepare a concise portfolio case study.


### Planned next work

**Phase 5 — Statistical and Business Analysis**
- formulate analytical questions and hypotheses;
- investigate site-level performance differences;
- test temporal and weather associations with appropriate statistical methods;
- assess spatial patterns within the limits of available data;
- quantify uncertainty and avoid causal claims unsupported by the study design.

**Phase 6 — Power BI Data Modelling and DAX**
- define the reporting model and relationships;
- establish date/time and geographic dimensions as appropriate;
- create and validate DAX measures.

**Phase 7 — Power BI Dashboard Development**
- design report pages around clear analytical questions;
- build KPI, trend, geographic, and site-comparison views;
- validate filters, interactions, and metric consistency.

**Phase 8 — Business Insights and Recommendations**
- translate validated findings into operationally relevant insights;
- distinguish evidence, interpretation, and recommendations;
- state limitations and additional data needed for stronger decisions.

**Phase 9 — QA and Reproducibility**
- rerun SQL and analytical checks;
- validate dashboard outputs against source queries;
- document execution steps and dependencies.

**Phase 10 — Documentation and Portfolio Publication**
- finalize the README and project narrative;
- publish SQL, documentation, and selected visual outputs;
- prepare a concise portfolio case study.

## 10. Current conclusion

The project has established a structured PostgreSQL foundation for two complementary EV charging data sources. Eight source tables are loaded, seven analytical views are built, database relationships and indexes have been inspected, and key analytical outputs have been validated against source data and prior EDA results.

The current work establishes a reproducible analytical foundation. It does not yet constitute completed statistical inference, Power BI reporting, or final business recommendations. Those activities remain in subsequent project phases.
