# Phase 3 — Data Cleaning, Transformation, and Validation Log

## 1. Overview

Phase 3 establishes reproducible ingestion, cleaning, transformation, validation, and export workflows for the two independent data sources used in the EV Charging Infrastructure & Operational Intelligence project.

The two datasets represent separate analytical domains:

- **AFDC:** Historical US EV charging station inventory snapshots, 2020–2026.
- **CHARGED:** Hourly EV charging operations and supporting spatial data for Los Angeles, April–September 2023.

The datasets are maintained independently. No station-level join between AFDC and CHARGED was performed because their geographic scopes, granularities, and identifiers do not establish a verified common key.

### Phase 3 implementation structure

```text
src/
├── ingestion/
│   ├── afdc.py
│   └── charged.py
├── cleaning/
│   └── afdc.py
├── transformation/
│   └── charged.py
└── validation/
    ├── afdc.py
    └── charged.py

data/
├── raw/
├── processed/
│   ├── infrastructure/
│   └── operations/
└── data_dictionary/

notebooks/
├── 03_afdc_exploratory_data_analysis.ipynb
├── 04_charged_exploratory_data_analysis.ipynb
└── 05_data_cleaning_transformation_validation.ipynb
```

---

# 2. AFDC — Ingestion, Cleaning, and Validation

## 2.1 Ingestion

**Implementation:** `src/ingestion/afdc.py`

Seven historical CSV snapshots were loaded and consolidated into one DataFrame.

| Snapshot year | Records |
|---|---:|
| 2020 | 27,409 |
| 2021 | 31,895 |
| 2022 | 50,412 |
| 2023 | 57,798 |
| 2024 | 69,390 |
| 2025 | 80,684 |
| 2026 | 84,538 |
| **Total** | **402,126** |

All seven snapshots contained identical source schemas with 76 columns in the same order.

A `snapshot_year` field was appended to identify the historical snapshot associated with each record, producing a consolidated dataset with 77 columns.

Ingestion validation confirmed:

- All seven expected snapshot files were present.
- All source schemas matched.
- All expected snapshot years were identified.
- No station IDs were missing.
- Individual snapshot record counts matched the Phase 1 source assessment.

## 2.2 ZIP Code Standardization

**Implementation:** `src/cleaning/afdc.py`

ZIP values were standardized while preserving the original source field.

Three additional fields were created:

- `zip_raw_text`
- `zip_code`
- `zip_quality_flag`

The source ZIP column contained mixed representations, including strings and floating-point values.

Leading zeros were restored for selected states where the source representation had lost them. Puerto Rico ZIP values were also handled separately.

Placeholder values such as `0`, `0.0`, `00000`, and `TEST` were flagged. Nonstandard Canadian fragments and suspicious alphanumeric values were retained for review rather than forcibly normalized.

The final quality classification was:

| Quality flag | Records |
|---|---:|
| `valid_5_digit` | 391,971 |
| `leading_zero_restored` | 10,110 |
| `review_nonstandard` | 21 |
| `placeholder_or_invalid` | 10 |
| `review_four_digit` | 9 |
| `review_three_digit` | 1 |
| `missing` | 4 |
| **Total** | **402,126** |

The original `ZIP` field remained unchanged.

No missing ZIP values were imputed. The standardized ZIP field retained unresolved values as missing, while the quality flags preserved the reason for their classification.

## 2.3 AFDC Date Standardization and Quality Validation

Four AFDC date fields were standardized into datetime columns:

- `open_date`
- `expected_date`
- `date_last_confirmed`
- `updated_at`

The `updated_at` field retains its UTC timezone.

All nonmissing source values were successfully parsed, with zero conversion failures. Original missing values were preserved, and no records were removed.

| Standardized field | Nonmissing source values | Conversion failures |
|---|---:|---:|
| `open_date` | 341,474 | 0 |
| `expected_date` | 17,427 | 0 |
| `date_last_confirmed` | 401,260 | 0 |
| `updated_at` | 402,126 | 0 |

Open-date validation against each record's January 20 snapshot date identified:

- 341,463 records with valid open dates.
- 60,652 records with missing open dates.
- 11 records with open dates later than their snapshot dates.

The `open_date_quality_flag` classification was:

| Quality flag | Records |
|---|---:|
| `valid` | 341,463 |
| `missing` | 60,652 |
| `after_snapshot_date` | 11 |
| **Total** | **402,126** |

Future-dated records were retained and flagged as `after_snapshot_date`. They were not automatically corrected or discarded because their cause has not been established.

## 2.4 AFDC Nullable Boolean Standardization

The `Restricted Access` and `EV Workplace Charging` fields were converted to Pandas nullable Boolean (`boolean`) dtype.

Missing values were preserved rather than imputed as `False`.

| Field | True | False | Missing |
|---|---:|---:|---:|
| Restricted Access | 5,854 | 140,635 | 255,637 |
| EV Workplace Charging | 6,404 | 228,150 | 167,572 |

The substantial missingness limits interpretation of these fields. Analyses must distinguish explicitly recorded Boolean values from unavailable information.

Validation confirmed that all 402,126 source records were preserved.

## 2.5 AFDC Numeric Data Type Standardization

The numeric fields were reviewed and classified according to their analytical meaning.

Three EVSE equipment-count columns were converted to Pandas nullable integer (`Int64`) dtype after confirming that all populated values were nonnegative integers.

| Field | Nonmissing | Missing | Minimum | Maximum |
|---|---:|---:|---:|---:|
| EV Level1 EVSE Num | 5,447 | 396,679 | 1 | 90 |
| EV Level2 EVSE Num | 349,518 | 52,608 | 1 | 379 |
| EV DC Fast Count | 58,837 | 343,289 | 1 | 120 |

`Federal Agency ID` was converted to nullable integer dtype while retaining its identifier semantics.

Latitude and longitude remained floating-point fields and passed geographic range validation.

The transformation preserved all 402,126 records. Missing equipment counts were not imputed as zero.

Equipment-count reporting coverage was:

| Equipment type | Reporting coverage |
|---|---:|
| Level 1 | 1.35% |
| Level 2 | 86.92% |
| DC Fast | 14.63% |

This variation must be considered when interpreting historical equipment-count trends.

## 2.6 AFDC Station Identifier Integrity

Station identifiers were validated within each annual snapshot using the composite key `(snapshot_year, ID)`.

All seven snapshots passed validation:

| Snapshot year | Records | Unique IDs | Missing IDs | Duplicate IDs |
|---|---:|---:|---:|---:|
| 2020 | 27,409 | 27,409 | 0 | 0 |
| 2021 | 31,895 | 31,895 | 0 | 0 |
| 2022 | 50,412 | 50,412 | 0 | 0 |
| 2023 | 57,798 | 57,798 | 0 | 0 |
| 2024 | 69,390 | 69,390 | 0 | 0 |
| 2025 | 80,684 | 80,684 | 0 | 0 |
| 2026 | 84,538 | 84,538 | 0 | 0 |
| **Total** | **402,126** | **402,126** | **0** | **0** |

Overall validation confirmed:

- Total records: 402,126.
- Missing station IDs: 0.
- Duplicate station IDs within snapshots: 0.
- Unique snapshot-ID combinations: 402,126.

The station ID is suitable as the station-level identifier within each annual snapshot. Repeated IDs across different snapshot years are retained because they represent historical observations of the same station.

## 2.7 Geographic Field Standardization

**Source fields:** `State`, `Latitude`, `Longitude`

**Standardized fields:**

- `state_code`
- `state_quality_flag`
- `coordinate_quality_flag`
- `coordinate_duplicate_flag`

### State standardization

The source `State` field was retained unchanged.

A standardized `state_code` field was created by trimming whitespace and converting state codes to uppercase. The full value `Puerto Rico` was mapped to `PR`, while unrecognized values and missing states were flagged rather than automatically corrected.

| Quality flag | Records |
|---|---:|
| `valid_state_code` | 402,096 |
| `missing_state` | 15 |
| `nonstandard_state_code` | 14 |
| `standardized_to_PR` | 1 |
| **Total** | **402,126** |

The 14 nonstandard records include Canadian province codes, unrecognized codes, and an inconsistent territory value. These records were retained for review.

### Coordinate quality

The original latitude and longitude fields were preserved.

A broad geographic screening envelope (latitude 17–72 and longitude -180 to -60) was used to identify potential coordinate anomalies. Two known placeholder patterns were classified separately.

| Quality flag | Records |
|---|---:|
| `within_screening_envelope` | 402,072 |
| `placeholder_1_minus_1` | 31 |
| `outside_us_envelope` | 17 |
| `placeholder_zero_zero` | 6 |
| **Total** | **402,126** |

The screening envelope is a coarse rectangular filter, not a definitive geographic boundary validation.

Records outside it were retained and flagged; no coordinates were automatically corrected.

### Duplicate coordinates

A duplicate-coordinate flag was generated by grouping records on `snapshot_year`, `Latitude`, and `Longitude`.

A total of 19,861 records belonged to coordinate groups containing more than one record.

Duplicate coordinates were retained because multiple charging stations may legitimately share a physical location. The flag is intended for further investigation, not record removal.

### Validation outcome

- Original `State`, `Latitude`, and `Longitude` values remained unchanged.
- All 402,126 records were preserved.
- No records were automatically removed or geographically relocated.
- State and coordinate quality classifications reconciled to the complete dataset.

**Decision:** Preserve the original geographic attributes and use standardized fields and quality flags for downstream analysis. Investigate anomalies individually before making any corrections.

## 2.8 AFDC Final Data-Quality Validation

**Implementation:** `src/validation/afdc.py`

The complete cleaned AFDC dataset was evaluated using the reusable validation function `validate_afdc_data()`.

### Validation results

| Metric | Result |
|---|---:|
| Total validation checks | 27 |
| Passed | 27 |
| Failed | 0 |
| Overall status | PASS |
| Raw records | 402,126 |
| Cleaned records | 402,126 |
| Raw columns | 77 |
| Cleaned columns | 89 |

Validation covered:

1. Record integrity, including row preservation and station ID uniqueness within each snapshot.
2. Expected snapshot-year coverage from 2020 through 2026.
3. Required schema and retention of original source columns.
4. Data types for numeric, Boolean, date, and geographic fields.
5. Preservation of original ZIP, State, Latitude, and Longitude values.
6. Completeness and validity of ZIP, date, state, and coordinate quality classifications.

**Outcome:** All 27 checks passed. The cleaned AFDC dataset is approved for export to the processed infrastructure data directory.

## 2.9 AFDC Parquet Export

The cleaned AFDC dataset was exported to `data/processed/infrastructure/`.

| File | Purpose |
|---|---|
| `afdc_stations_cleaned.parquet` | Consolidated cleaned historical station data |
| `afdc_validation_report.csv` | AFDC validation results |

The mixed-type source ZIP column required an export-specific string conversion. The cleaned in-memory DataFrame was not modified.

### Round-trip validation

The exported Parquet file was read back and compared against the export DataFrame.

**Result: 11/11 checks passed.**

Validation confirmed preservation of:

- Row and column counts.
- Column names and order.
- Station IDs and snapshot years.
- ZIP values.
- Nullable integer and Boolean fields.
- `updated_at` values and UTC timezone.

---

# 3. CHARGED — Ingestion and Transformation

## 3.1 Source Ingestion

**Implementation:** `src/ingestion/charged.py`

All ten CHARGED source files were loaded successfully.

| Source file | Records | Columns |
|---|---:|---:|
| `chargers.csv` | 506 | 7 |
| `distance.csv` | 229 | 230 |
| `duration.csv` | 4,392 | 230 |
| `e_price.csv` | 4,392 | 230 |
| `info.csv` | 1 | 9 |
| `poi.csv` | 42,782 | 4 |
| `s_price.csv` | 4,392 | 230 |
| `sites.csv` | 229 | 9 |
| `volume.csv` | 4,392 | 230 |
| `weather.csv` | 4,392 | 19 |

### `info.csv` schema correction

The original `info.csv` header contained eight fields, while its data row contained nine fields.

The corrected nine-field schema was assigned during ingestion without modifying the raw source file:

1. `city`
2. `country`
3. `abbreviation`
4. `total_chargers`
5. `total_sites`
6. `DBSCAN_eps`
7. `total_duration`
8. `total_volume`
9. `avg_power`

The corrected metadata row identifies Los Angeles, United States, with abbreviation `LOA`, 506 chargers, and 229 sites.

### Matrix structure

The four operational matrices were identified as:

- `volume.csv`
- `duration.csv`
- `e_price.csv`
- `s_price.csv`

The first column of `volume.csv` and `duration.csv` was originally named `Unnamed: 0`. It was renamed to `time` during ingestion to standardize the matrix structure.

The distance matrix's first column was renamed to `site_id`, and the POI identifier column was renamed to `poi_id`.

## 3.2 Operational Matrix Timestamp and Site Alignment

Each operational matrix contained 4,392 hourly records and 229 site columns.

The timestamp coverage was:

- First timestamp: April 1, 2023, 00:00.
- Last timestamp: September 30, 2023, 23:00.

Validation confirmed:

| Validation | Result |
|---|---|
| Invalid timestamps in all four matrices | 0 |
| Duplicate timestamps in all four matrices | 0 |
| Identical timestamp sequences | Yes |
| Identical site ID sets | Yes |
| Site IDs matching `sites.csv` | Yes |
| Missing site IDs | 0 |
| Unexpected site IDs | 0 |

All four matrices therefore have matching timestamp and site dimensions.

## 3.3 Operational Matrix Reshaping

**Implementation:** `src/transformation/charged.py`

The four wide operational matrices were reshaped into a long-format site-hour fact table.

The standardized measurement fields are:

| Source field | Standardized field | Unit |
|---|---|---|
| `volume` | `volume_kwh` | kWh |
| `duration` | `duration_hours` | Hours |
| `e_price` | `e_price_usd_per_kwh` | USD/kWh |
| `s_price` | `s_price_usd_per_kwh` | USD/kWh |

The resulting table has the grain of one site per hour.

Expected record count:

\[
4,392 \times 229 = 1,005,768
\]

### Fact table validation

| Validation | Result |
|---|---:|
| Expected rows | 1,005,768 |
| Actual rows | 1,005,768 |
| Unique timestamps | 4,392 |
| Unique sites | 229 |
| Duplicate timestamp–site pairs | 0 |
| Missing values across operational measures | 0 |

The resulting table initially contained six columns:

- `site_id`
- `volume_kwh`
- `timestamp`
- `duration_hours`
- `e_price_usd_per_kwh`
- `s_price_usd_per_kwh`

All four operational matrices were combined through validated one-to-one merges on `timestamp` and `site_id`.

No records were lost during reshaping.

## 3.4 Timestamp Localization and Weather Integration

The CHARGED source documentation identifies the time series as Los Angeles local time. The original CSV timestamps were timezone-naive.

The operational and weather timestamps were localized to:

`America/Los_Angeles`

The dataset covers April–September 2023, during which Los Angeles observes a consistent UTC offset of -07:00.

### Weather timestamp validation

The weather dataset contained 4,392 records and 19 columns.

| Validation | Result |
|---|---:|
| Weather records | 4,392 |
| Invalid timestamps | 0 |
| Duplicate timestamps | 0 |
| First timestamp | 2023-04-01 00:00 |
| Last timestamp | 2023-09-30 23:00 |
| Matching fact-table timestamps | 4,392 |
| Unmatched timestamps | 0 |

The timestamp sets matched exactly.

### Weather integration

Weather attributes were merged into the operational fact table using a many-to-one relationship:

- Each weather record represents one hour.
- Each hour corresponds to 229 site-hour records.
- Weather observations are therefore repeated across sites for the same hour.

The merged fact table contains:

**1,005,768 rows × 24 columns.**

No operational records were lost, and no merged temperature values were missing.

### Weather missingness

The `preciptype` field contained:

| Value | Records |
|---|---:|
| Missing | 4,321 |
| `rain` | 71 |
| **Total** | **4,392** |

The 4,321 missing values represent 98.38% of weather observations.

Missing precipitation-type values were preserved rather than replaced with `"none"` because missing information does not establish the absence of precipitation.

The `conditions` field was retained as its original integer-coded field. No unsupported category labels were assigned.

The independent weather dataset was also retained for traceability.

## 3.5 Site and Charger Metadata Validation

The `sites.csv` and `chargers.csv` datasets were inspected independently.

### Site metadata

| Attribute | Result |
|---|---:|
| Records | 229 |
| Columns | 9 |
| Unique site IDs | 229 |
| Duplicate site IDs | 0 |
| Missing values | 0 |

### Charger metadata

| Attribute | Result |
|---|---:|
| Records | 506 |
| Columns | 7 |
| Unique charger IDs | 506 |
| Duplicate charger IDs | 0 |
| Missing values | 0 |

### Site–charger relationship

The charger records were grouped by site and compared against `sites.charger_num`.

| Validation | Result |
|---|---:|
| Sites checked | 229 |
| Matching charger counts | 229 |
| Mismatching charger counts | 0 |
| Missing charger site references | 0 |
| Charger references absent from site metadata | 0 |

Every charger belongs to an existing site, and the actual number of charger records matches the site metadata for all 229 sites.

The site and charger tables were retained separately to preserve their one-to-many relationship.

## 3.6 POI Dataset Validation

The POI dataset contains 42,782 records and four fields:

- `poi_id`
- `type`
- `longitude`
- `latitude`

Validation confirmed:

| Validation | Result |
|---|---:|
| Records | 42,782 |
| Unique POI IDs | 42,782 |
| Duplicate POI IDs | 0 |
| Missing values | 0 |
| Distinct POI types | 148 |

The largest POI categories were:

| POI type | Records |
|---|---:|
| other | 22,633 |
| parking | 5,590 |
| restaurant | 2,283 |
| fast_food | 1,206 |
| place_of_worship | 1,102 |

The original POI classifications were retained without unnecessary category consolidation.

The POI dataset was preserved as an independent spatial reference table.

## 3.7 Distance Matrix Validation

The distance matrix was inspected as a site-to-site spatial reference dataset.

After standardization, the matrix contained 229 rows and 229 distance columns, with an additional `site_id` field when represented as a tabular dataset.

| Validation | Result |
|---|---:|
| Matrix dimensions | 229 × 229 |
| Unique row site IDs | 229 |
| Unique column site IDs | 229 |
| Row and column IDs match | Yes |
| Missing values | 0 |
| Minimum distance | 0 km |
| Maximum distance | 67.14598175303817 km |
| Diagonal all zero | Yes |
| Matrix symmetric | Yes |

The matrix is structurally valid and was retained independently from the operational fact table.

Distance values were not merged into the site-hour table.

## 3.8 CHARGED Final Data-Quality Validation

**Implementation:** `src/validation/charged.py`

The reusable validation function `validate_charged_data()` was executed against the ingested and transformed datasets.

### Validation results

| Metric | Result |
|---|---:|
| Total validation checks | 22 |
| Passed | 22 |
| Failed | 0 |
| Overall status | PASS |

Validation covered:

1. Source record counts and the corrected `info` schema.
2. Uniqueness of site, charger, and POI identifiers.
3. Valid charger-to-site references.
4. Reconciliation of site charger counts.
5. Expected fact table record count.
6. Uniqueness of timestamp–site combinations.
7. Expected site and timestamp coverage.
8. Completeness of operational measures.
9. Weather timestamp alignment.
10. Completeness of merged temperature observations.
11. Preservation of precipitation-type missingness.
12. Los Angeles timezone localization.
13. Distance matrix dimensions, symmetry, diagonal values, and missingness.

**Outcome:** All 22 checks passed. The CHARGED transformed datasets are approved for export.

---

# 4. CHARGED — Processed Data Exports

## 4.1 Export Structure

The processed CHARGED datasets were exported to:

`data/processed/operations/`

| File | Dimensions | Approximate size |
|---|---:|---:|
| `charged_site_hourly.parquet` | 1,005,768 × 24 | 8.11 MB |
| `charged_weather_hourly.parquet` | 4,392 × 19 | 0.12 MB |
| `charged_sites.parquet` | 229 × 9 | 0.02 MB |
| `charged_chargers.parquet` | 506 × 7 | 0.03 MB |
| `charged_poi.parquet` | 42,782 × 4 | 1.08 MB |
| `charged_distance_matrix.parquet` | 229 × 230 | 0.57 MB |
| `charged_info.parquet` | 1 × 9 | 0.01 MB |

Validation reports:

- `charged_validation_report.csv`
- `charged_roundtrip_validation_report.csv`

The original raw source files remained unchanged.

## 4.2 Distance Matrix Parquet Compatibility

During the initial Parquet round-trip validation, the distance matrix failed three checks:

- Column order.
- Value preservation under DataFrame equality.
- Data type preservation under DataFrame equality.

Inspection established that the underlying distance values and numeric data types were preserved. The difference was caused by column-name serialization:

- Original destination site ID column labels were integers (`0`–`228`).
- Reloaded Parquet column labels were strings (`"0"`–`"228"`).

The distance matrix export was corrected by standardizing destination site ID column labels to strings before serialization.

The original numeric distance values and row site identifiers were retained.

### Targeted distance matrix round-trip validation

| Check | Result |
|---|---|
| Dimensions preserved | PASS |
| Column order preserved | PASS |
| Values preserved | PASS |
| Data types preserved | PASS |
| Site IDs preserved | PASS |
| Distance values numeric | PASS |
| **Total** | **6/6 passed** |

## 4.3 Complete CHARGED Parquet Round-Trip Validation

All seven exported datasets were read back and compared against their in-memory export DataFrames.

Four checks were applied to each dataset:

1. Dimensions.
2. Column order.
3. Value preservation.
4. Data type preservation.

### Results

| Dataset | Checks | Passed | Failed |
|---|---:|---:|---:|
| `charged_site_hourly` | 4 | 4 | 0 |
| `charged_weather_hourly` | 4 | 4 | 0 |
| `charged_sites` | 4 | 4 | 0 |
| `charged_chargers` | 4 | 4 | 0 |
| `charged_poi` | 4 | 4 | 0 |
| `charged_distance_matrix` | 4 | 4 | 0 |
| `charged_info` | 4 | 4 | 0 |
| **Total** | **28** | **28** | **0** |

**Overall status: PASS.**

All seven datasets preserved their dimensions, column order, values, and data types after Parquet export and reload.

---

# 5. Data Quality Decisions and Analytical Limitations

The following constraints must remain explicit in subsequent analysis, SQL modelling, and reporting.

## 5.1 AFDC

- Historical snapshot differences represent changes in recorded inventory, not verified physical station construction or closure.
- EVSE equipment counts represent charging ports, not station counts.
- Missing equipment counts must not be interpreted as zero.
- Connector prevalence represents station records containing a connector type, not physical connector-port counts or usage.
- Coordinate duplicates are not automatically errors; multiple charging stations may legitimately share a location.
- Geographic screening flags are indicators for review, not definitive proof of invalid coordinates.
- ZIP codes with unresolved or nonstandard representations should not be treated as verified postal codes.
- Missing access and ownership information limits interpretation of public/private infrastructure characteristics.
- Future-dated open dates were retained and flagged because their cause has not been established.

## 5.2 CHARGED

- `volume_kwh` represents energy, not charging-session counts.
- `duration_hours` represents accumulated duration, not charger occupancy.
- The 229 sites are DBSCAN-generated virtual sites and are not necessarily equivalent to physical charging stations.
- The six previously identified volume–duration mismatches at Site 138 are retained; they are not silently corrected.
- Site metadata totals and hourly operational aggregates are not interchangeable. Hourly energy remains the primary measure for operational analysis.
- The `sites.area` unit and interpretation have not been independently verified.
- Weather measurements are shared hourly observations, not independently measured site-level weather.
- Missing `preciptype` values must not be interpreted as an absence of precipitation.
- The distance matrix describes distances between virtual sites, not necessarily road-network travel distances.
- No causal conclusions should be drawn from descriptive correlations alone.

---

# 6. Phase 3 Completion Summary

## 6.1 AFDC

| Workstream | Result |
|---|---|
| Ingestion | Complete |
| ZIP standardization | Complete |
| Date standardization | Complete |
| Nullable Boolean standardization | Complete |
| Numeric data type standardization | Complete |
| Station ID integrity validation | Complete |
| Geographic standardization | Complete |
| Final validation | 27/27 passed |
| Parquet export | Complete |
| Parquet round-trip validation | 11/11 passed |

## 6.2 CHARGED

| Workstream | Result |
|---|---|
| Source ingestion | Complete |
| `info.csv` schema correction | Complete |
| Operational matrix alignment | Complete |
| Operational reshaping | Complete |
| Timezone localization | Complete |
| Weather integration | Complete |
| Site and charger validation | Complete |
| POI validation | Complete |
| Distance matrix validation | Complete |
| Final validation | 22/22 passed |
| Parquet export | Complete |
| Parquet round-trip validation | 28/28 passed |

## 6.3 Overall Outcome

Phase 3 data ingestion, cleaning, transformation, validation, and export are complete for both source domains.

| Validation category | Total checks | Passed | Failed |
|---|---:|---:|---:|
| AFDC final validation | 27 | 27 | 0 |
| AFDC Parquet round-trip | 11 | 11 | 0 |
| CHARGED final validation | 22 | 22 | 0 |
| CHARGED Parquet round-trip | 28 | 28 | 0 |
| **Total** | **88** | **88** | **0** |

The processed datasets are ready for downstream SQL modelling, database loading, and Power BI development.

Raw source files remain unchanged. Processed datasets are stored separately from raw data and should remain excluded from Git version control according to the project's `.gitignore` configuration.

---

# 7. Next Phase

**Phase 4 — Database Engineering and SQL Modelling**

The next phase will focus on:

1. PostgreSQL database and schema design.
2. Separate infrastructure and operations schemas.
3. Loading processed Parquet datasets into PostgreSQL.
4. Designing appropriate primary keys, foreign keys, and indexes.
5. Creating analytical views and SQL transformations.
6. Validating database row counts and relational integrity.
7. Preparing curated datasets for Power BI.

The AFDC and CHARGED domains will remain separate in the database unless a verified relationship is established in future work.