# Phase 1 — Data Acquisition & Source Assessment

**Project:** EV Charging Infrastructure & Operational Intelligence  
**Phase:** 1 — Data Acquisition & Source Assessment  
**Status:** Completed  
**Geographic scope:** United States (AFDC) and Los Angeles, California (CHARGED)

---

## 1. Executive Summary

This project uses two complementary datasets to examine electric vehicle charging infrastructure and operations.

1. **Alternative Fuels Data Center (AFDC):** Historical US alternative fuel station inventory snapshots, used to analyze infrastructure distribution, characteristics, and recorded inventory changes.
2. **CHARGED (Los Angeles):** Hourly charging operations and supporting contextual datasets, used to analyze energy consumption, charging duration, pricing, weather, and site-level characteristics.

The datasets represent different geographic scopes, observation periods, and analytical levels. They will therefore be maintained as two independent analytical domains rather than joined at station level.

Both sources have been acquired and assessed for schema consistency, identifier integrity, temporal coverage, missing values, geographic consistency, and known data limitations.

## 2. Dataset A — AFDC Historical Station Data

### 2.1 Source

- Provider: US Department of Energy, Alternative Fuels Data Center
- Dataset: Alternative Fuel Stations — Historical Data
- Official documentation: https://afdc.energy.gov/data_download/historical_stations_format
- Format: CSV
- Fuel type: Electric
- Country: United States
- Station access: All
- Station status: All

### 2.2 Acquisition scope

Seven historical snapshots were downloaded, each representing January 20 of the corresponding year.

| Snapshot year | Records |
|---:|---:|
| 2020 | 27,409 |
| 2021 | 31,895 |
| 2022 | 50,412 |
| 2023 | 57,798 |
| 2024 | 69,390 |
| 2025 | 80,684 |
| 2026 | 84,538 |
| **Total** | **402,126** |

Each snapshot contains 76 columns with consistent column names and ordering.

### 2.3 Record-count changes

The number of records increased from 27,409 in 2020 to 84,538 in 2026.

- Absolute increase: 57,129 records
- Percentage increase: 208.43%

Year-over-year record-count changes:

| Year | Change |
|---:|---:|
| 2021 | +16.37% |
| 2022 | +58.06% |
| 2023 | +14.65% |
| 2024 | +20.06% |
| 2025 | +16.28% |
| 2026 | +4.78% |

These figures describe changes in exported records. They should not automatically be interpreted as the number of physical stations constructed or closed during each year.

### 2.4 Identifier and record validation

- No missing station IDs were identified.
- Station IDs were unique within each individual snapshot.
- No duplicate station IDs were identified within snapshots.
- All records had `Fuel Type Code = ELEC`.
- All records had `Country = US`.

### 2.5 Geographic and state-field observations

The assessment identified several geographic and state-field anomalies:

- Some snapshots contained state values such as `ON`, `QC`, `PR`, and `KA`.
- Some records had missing state values.
- A station record had a state value inconsistent with its apparent ZIP-code location.
- Several records had suspicious coordinates, unexpected geographic positions, or zero coordinates.
- A total of 72 unique station IDs were identified across the snapshots for geographic or state-related investigation.

These records will be retained in the raw data and investigated during EDA and data-quality preparation. A flagged record is not automatically a confirmed error.

### 2.6 Missing-value observations

Important missingness patterns included:

- `EV DC Fast Count`: approximately 82–88% missing.
- `EV Level1 EVSE Num`: approximately 97–99% missing.
- `EV Level2 EVSE Num`: approximately 9.7% missing in 2020, increasing to approximately 16.5% in 2026.
- `EV Pricing`: 16.13% missing in 2020 and 88.35% in 2026.
- `Facility Type`: approximately 58–75% missing.
- `Open Date`: entirely missing in 2020 and 2021; populated in later snapshots.
- `Restricted Access`: entirely missing in 2020 and 2021, with substantial missingness in later years.
- `Access Detail Code`: approximately 90–95% missing.
- `EV Connector Types`: low missingness, approximately 0.02–0.16%.
- `Access Code`: no missing values.

### 2.7 Equipment and access observations

- Populated equipment-count fields did not contain zero or negative counts.
- EV Level 2 equipment counts were more extensively populated than Level 1 and DC Fast counts.
- `Access Code` is the preferred field for public/private access analysis.
- Equipment counts represent EVSE counts, not station counts.
- Connector-type combinations require normalization for connector-level analysis.

### 2.8 Recommended analytical fields

Core fields:

- `ID`
- `Fuel Type Code`
- `Country`
- `State`
- `City`
- `ZIP`
- `Latitude`
- `Longitude`
- `Status Code`
- `Access Code`
- `EV Connector Types`
- `EV Level2 EVSE Num`
- `EV DC Fast Count`
- `Updated At`
- `Date Last Confirmed`

Conditional fields:

- `EV Pricing`
- `Open Date`
- `Facility Type`
- `Restricted Access`
- Access-detail fields

### 2.9 AFDC limitations

1. Historical snapshots represent exported inventory records, not verified physical construction and closure events.
2. Differences between snapshots may reflect changes in record coverage, corrections, or station attributes.
3. Missing equipment counts do not necessarily indicate zero equipment.
4. Geographic anomalies require investigation before geographic aggregation.
5. Connector combinations require normalization before connector-level reporting.

---

## 3. Dataset B — CHARGED Los Angeles

### 3.1 Source

- Dataset: CHARGED
- Research repository: https://github.com/IntelligentSystemsLab/CHARGED
- Geographic scope: Los Angeles, United States
- Dataset abbreviation: LOA
- Format: CSV
- Observation period: April 1–September 30, 2023
- Temporal frequency: Hourly

The standard LOA dataset was downloaded. The `LOA_remove_zero` variant was not used.

### 3.2 File inventory

Ten CSV files were acquired:

| File | Purpose |
|---|---|
| `volume.csv` | Hourly charging energy consumption |
| `duration.csv` | Hourly charging duration |
| `e_price.csv` | Electricity charging fee |
| `s_price.csv` | Service fee |
| `sites.csv` | Site-level infrastructure characteristics |
| `chargers.csv` | Charger-level infrastructure characteristics |
| `distance.csv` | Pairwise site distance matrix |
| `weather.csv` | Hourly weather observations |
| `poi.csv` | Points of interest |
| `info.csv` | Dataset-level summary information |

Total downloaded size: approximately 35.84 MB.

### 3.3 Temporal coverage

The four operational matrices and the weather dataset each contain 4,392 hourly observations.

April 1 through September 30, 2023, inclusive, represents 183 days or 4,392 hours.

Validation results:

- No invalid timestamps.
- No duplicate timestamps.
- 4,392 unique timestamps per file.
- No non-hourly intervals.
- All five time-series files have identical timestamp coverage.

The research documentation establishes that timestamps use each city's local time. For Los Angeles, the intended timezone is `America/Los_Angeles`. The CSV timestamps themselves are timezone-naive, so timezone assignment must be handled explicitly during transformation.

### 3.4 Infrastructure validation

| Validation | Result |
|---|---:|
| Unique sites | 229 |
| Unique chargers | 506 |
| Site IDs in `sites.csv` | 229 |
| Site IDs in operational matrices | 229 |
| Missing operational site IDs | 0 |
| Unexpected operational site IDs | 0 |
| Orphan chargers | 0 |
| Sites with matching charger counts | 229 |
| Sites with mismatched charger counts | 0 |

All charger records reference valid sites, and the site-level charger counts reconcile with the charger-level records.

### 3.5 Distance matrix validation

The distance matrix passed all structural checks:

- Dimensions: 229 × 229.
- Row identifiers match site IDs.
- Column identifiers match site IDs.
- Matrix is symmetric.
- Diagonal values are zero.
- Missing values: 0.
- Minimum distance: 0 km.
- Maximum distance: approximately 67.146 km.

The documented distance unit is kilometres.

### 3.6 Measurement definitions

| Field | Meaning | Unit |
|---|---|---|
| `volume` | Hourly charging energy consumption | kWh |
| `duration` | Charging duration accumulated within an hourly interval | Hours |
| `e_price` | Electricity charging fee | USD/kWh |
| `s_price` | Additional service fee | USD/kWh |
| `avg_power` | Average power | kW |
| `distance` | Geodesic distance between sites | km |

Weather fields include temperature, humidity, precipitation, wind, pressure, visibility, cloud coverage, solar radiation, solar energy, UV index, and weather conditions.

The source documentation defines the corresponding measurement units. The weather source is Visual Crossing.

### 3.7 Weather missingness

Only `preciptype` contains missing values.

| Column | Missing observations | Missing percentage |
|---|---:|---:|
| `preciptype` | 4,321 | 98.38% |
| All other weather columns | 0 | 0.00% |

The only observed non-missing precipitation-type value is `['rain']`, appearing in 71 hourly observations.

Missing precipitation-type values will be retained until their semantics are established. They will not automatically be classified as no precipitation.

### 3.8 Zero-value analysis

Both `volume` and `duration` contain 1,005,768 observations.

| Pattern | Observations | Percentage |
|---|---:|---:|
| Both volume and duration are zero | 219,670 | 21.84% |
| Volume zero, duration non-zero | 6 | 0.0006% |
| Volume non-zero, duration zero | 0 | 0.00% |
| Neither is zero | 786,092 | 78.16% |

The six mismatched observations all occur at site 138. Each has zero kWh volume and one hour of duration.

No negative volume or duration values were identified.

Zero values will be retained. They should not automatically be interpreted as confirmed inactivity, because the source authors applied zero-sequence interpolation during preprocessing.

### 3.9 `info.csv` schema discrepancy

The original file contains eight header fields but nine values in its data row.

The intended nine-field structure is:

- `city`
- `country`
- `abbreviation`
- `total_chargers`
- `total_sites`
- `DBSCAN_eps`
- `total_duration`
- `total_volume`
- `avg_power`

This discrepancy will be handled during ingestion by assigning the correct documented schema. The raw source file will remain unchanged.

### 3.10 Preprocessing limitations

The CHARGED research dataset is already processed rather than raw charging-session data.

The source authors report:

- IQR-based anomaly detection and correction.
- Zero-sequence interpolation.
- DBSCAN-based geographic clustering of chargers into virtual sites.

The hourly data is aggregated from five-minute observations.

Therefore:

1. The dataset must not be described as untouched raw transaction data.
2. The 229 sites represent geographically clustered virtual sites, not necessarily 229 individual physical charging stations.
3. `volume` measures energy consumption, not session counts.
4. `duration` measures accumulated charging duration, not charger occupancy.
5. Zero values must be interpreted in the context of the source's preprocessing.

---

## 4. Analytical Architecture

AFDC and CHARGED will be maintained as separate analytical domains.

### Domain A — Infrastructure

**Source:** AFDC

Purpose:
- Analyze US infrastructure distribution.
- Examine historical inventory changes.
- Compare access types and charging equipment.
- Investigate geographic coverage and connector distribution.

### Domain B — Charging Operations

**Source:** CHARGED

Purpose:
- Analyze hourly charging energy consumption.
- Examine charging duration patterns.
- Investigate site-level differences.
- Explore pricing and weather relationships.

The two datasets will not be joined at station level because they do not share a verified station identifier or common station-level observation structure.

---

## 5. Data Storage and Reproducibility

Raw source files are retained in:

- `data/raw/afdc/`
- `data/raw/charged/`

The project repository excludes raw and processed datasets from Git version control to avoid committing large source files.

Source assessment notebooks are maintained in `notebooks/`, while consolidated documentation is maintained in `docs/`.

Raw data must remain unchanged. Any corrections, normalization, or transformation will be performed in subsequent project phases and documented.

---

## 6. Phase 1 Completion

The following activities have been completed:

- Acquired seven AFDC historical snapshots.
- Acquired ten CHARGED CSV files.
- Inspected schemas and file inventories.
- Validated station, site, and charger identifiers.
- Checked geographic and distance-matrix consistency.
- Validated timestamp coverage and alignment.
- Assessed missing values and zero-value patterns.
- Reviewed measurement definitions and source preprocessing.
- Documented known source limitations and schema issues.
- Established separate analytical domains for infrastructure and operations.

**Phase 1 status: COMPLETED**

**Next phase:** Phase 2 — Exploratory Data Analysis (EDA).

Planned notebooks:

- `03_afdc_exploratory_data_analysis.ipynb`
- `04_charged_exploratory_data_analysis.ipynb`

No source-data cleaning or transformation is performed as part of this assessment phase.