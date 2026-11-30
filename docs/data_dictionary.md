# Data Dictionary

## 1. Overview

This document describes the database structure and analytical views for the EV Charging Infrastructure & Operational Intelligence project.

The database contains three schemas:

- `afdc`: cleaned and quality-annotated Alternative Fuels Data Center station snapshots.
- `charged`: site, charger, hourly operations, weather, point-of-interest, distance, and dataset metadata tables.
- `analytics`: seven analytical views built from the two source datasets.

**Metadata source:** PostgreSQL `information_schema.columns` export supplied for this project. It contains 263 column records across 15 tables/views.

**Definition sources:** The SQL definitions in `sql/analytics/01_create_afdc_views.sql` and `sql/analytics/02_create_charged_views.sql`.

### Important metadata interpretation

- `is_nullable` describes the database column definition, not whether the current data contains missing values.
- The export reports `YES` for all columns in analytical views. This is PostgreSQL view metadata behavior; it should not be interpreted as proof that every view column contains NULL values.
- Source field descriptions below are concise interpretations based on the field names and their use in the project. They do not replace the original dataset's codebooks or documentation.
- Units are included where they are explicit in field names or established by the SQL definitions. Where a source field's unit or coded values are not established here, consult the dataset documentation rather than assuming.

## 2. Schema inventory



| Schema | Object | Object type | Columns |
| --- | --- | --- | --- |
| afdc | station_snapshots | Source table | 57 |
| analytics | vw_afdc_annual_inventory | Analytical view | 11 |
| analytics | vw_afdc_state_inventory | Analytical view | 6 |
| analytics | vw_afdc_station_details | Analytical view | 34 |
| analytics | vw_charged_site_performance | Analytical view | 21 |
| analytics | vw_charged_spatial_intelligence | Analytical view | 31 |
| analytics | vw_charged_temporal_patterns | Analytical view | 11 |
| analytics | vw_charged_weather_impact | Analytical view | 34 |
| charged | chargers | Source table | 7 |
| charged | dataset_info | Source table | 10 |
| charged | hourly_operations | Source table | 6 |
| charged | poi | Source table | 4 |
| charged | site_distances | Source table | 3 |
| charged | sites | Source table | 9 |
| charged | weather_hourly | Source table | 19 |


## 3. Source tables



### `afdc.station_snapshots`


**Purpose:** Station-level AFDC inventory snapshots, including source attributes, parsed dates, and data-quality flags. **Grain:** one station per snapshot year. **Primary key:** (`station_id`, `snapshot_year`).


| Column | PostgreSQL type | Nullable | Default | Description |
| --- | --- | --- | --- | --- |
| station_id | bigint | No | — | AFDC station identifier. |
| snapshot_year | smallint | No | — | Year represented by the AFDC inventory snapshot. |
| fuel_type_code | text | No | — | Fuel type classification code. |
| station_name | text | Yes | — | Name of the charging station. |
| street_address | text | Yes | — | Street address of the station. |
| intersection_directions | text | Yes | — | Directions or intersection details for locating the station. |
| city | text | Yes | — | City associated with the station. |
| state | text | Yes | — | State or administrative region name. |
| zip_source | text | Yes | — | Source ZIP/postal-code field. |
| station_phone | text | Yes | — | Station contact telephone number. |
| status_code | text | No | — | Station status classification code. |
| expected_date_raw | text | Yes | — | Original, unparsed expected operational date value. |
| groups_with_access_code | text | No | — | Access-group classification or code. |
| access_days_time | text | Yes | — | Days and hours when the station is accessible. |
| cards_accepted | text | Yes | — | Payment cards accepted, where reported. |
| access_days_time_french | text | Yes | — | French-language access-hours description. |
| groups_with_access_code_french | text | No | — | French-language access-group description/code. |
| access_code | text | Yes | — | Station access classification code. |
| access_detail_code | text | Yes | — | More detailed access classification code. |
| restricted_access | boolean | Yes | — | Indicator or description of access restrictions. |
| ev_level1_evse_num | integer | Yes | — | Reported count of Level 1 EVSE units. |
| ev_level2_evse_num | integer | Yes | — | Reported count of Level 2 EVSE units. |
| ev_dc_fast_count | integer | Yes | — | Reported count of DC Fast EVSE units. |
| ev_other_info | text | Yes | — | Additional EV equipment information. |
| ev_network | text | Yes | — | Charging network name. |
| ev_network_web | text | Yes | — | Charging network website. |
| ev_connector_types | text | Yes | — | Connector types reported at the station. |
| ev_on_site_renewable_source | text | Yes | — | On-site renewable energy source information. |
| ev_workplace_charging | boolean | Yes | — | Workplace charging indicator or information. |
| ev_pricing | text | Yes | — | Charging pricing information. |
| geocode_status | text | Yes | — | Geocoding status or quality information. |
| latitude | double precision | No | — | Latitude coordinate. |
| longitude | double precision | No | — | Longitude coordinate. |
| country | text | No | — | Country associated with the station. |
| state_code | text | Yes | — | State or region abbreviation/code. |
| date_last_confirmed_raw | text | Yes | — | Original, unparsed last-confirmed date value. |
| updated_at_raw | text | No | — | Original timestamp/date text from the source. |
| open_date_raw | text | Yes | — | Original, unparsed opening-date value. |
| owner_type_code | text | Yes | — | Station owner-type classification code. |
| federal_agency_id | bigint | Yes | — | Federal agency identifier, where applicable. |
| federal_agency_name | text | Yes | — | Federal agency name, where applicable. |
| federal_agency_code | text | Yes | — | Federal agency code, where applicable. |
| facility_type | text | Yes | — | Facility type classification. |
| nps_unit_name | text | Yes | — | National Park Service unit name, where applicable. |
| maximum_vehicle_class | text | Yes | — | Maximum vehicle class accommodated, where reported. |
| funding_sources | text | Yes | — | Reported funding source information. |
| zip_raw_text | text | Yes | — | Preserved raw ZIP/postal-code text. |
| zip_code | text | Yes | — | Cleaned or standardized ZIP/postal-code text. |
| zip_quality_flag | text | No | — | ZIP/postal-code quality classification assigned during preparation. |
| open_date | date | Yes | — | Parsed opening date. |
| expected_date | date | Yes | — | Parsed expected operational date. |
| date_last_confirmed | date | Yes | — | Parsed last-confirmed date. |
| updated_at | timestamp with time zone | No | — | Parsed or standardized record update timestamp. |
| open_date_quality_flag | text | No | — | Opening-date quality classification. |
| state_quality_flag | text | No | — | State/state-code quality classification. |
| coordinate_quality_flag | text | No | — | Coordinate quality classification. |
| coordinate_duplicate_flag | boolean | No | — | Indicator for coordinates shared with another station record. |


### `charged.sites`


**Purpose and grain:** Site master records and site-level metadata. Grain: one row per site. Primary key: `site_id`.


| Column | PostgreSQL type | Nullable | Default | Description |
| --- | --- | --- | --- | --- |
| site_id | bigint | No | — | CHARGED site identifier. |
| longitude | double precision | No | — | Longitude coordinate. |
| latitude | double precision | No | — | Latitude coordinate. |
| charger_num | integer | No | — | Number of chargers recorded in site metadata. |
| total_duration | double precision | No | — | Source metadata total duration; unit follows dataset metadata. |
| total_volume | double precision | No | — | Source metadata total energy/volume; unit follows dataset metadata. |
| avg_power | double precision | No | — | Source metadata average power; unit follows dataset metadata. |
| perimeter | double precision | No | — | Site perimeter measure; unit is not specified in this export. |
| area | double precision | No | — | Site area measure; unit is not specified in this export. |


### `charged.chargers`


**Purpose and grain:** Registered charger records associated with sites. Grain: one row per charger. Primary key: `charger_id`.


| Column | PostgreSQL type | Nullable | Default | Description |
| --- | --- | --- | --- | --- |
| charger_id | bigint | No | — | Unique charger identifier. |
| longitude | double precision | No | — | Longitude coordinate. |
| latitude | double precision | No | — | Latitude coordinate. |
| site_id | bigint | No | — | CHARGED site identifier. |
| total_duration | double precision | No | — | Source metadata total duration; unit follows dataset metadata. |
| total_volume | double precision | No | — | Source metadata total energy/volume; unit follows dataset metadata. |
| avg_power | double precision | No | — | Source metadata average power; unit follows dataset metadata. |


### `charged.hourly_operations`


**Purpose and grain:** Hourly site-level charging observations and prices. Grain: one row per site and timestamp. Primary key: (`site_id`, `timestamp`).


| Column | PostgreSQL type | Nullable | Default | Description |
| --- | --- | --- | --- | --- |
| timestamp | timestamp with time zone | No | — | Hourly observation timestamp. |
| site_id | bigint | No | — | CHARGED site identifier. |
| volume_kwh | double precision | No | — | Energy volume for the operational observation, in kWh. |
| duration_hours | double precision | No | — | Charging duration for the operational observation, in hours. |
| e_price_usd_per_kwh | double precision | No | — | Energy price in USD per kWh. |
| s_price_usd_per_kwh | double precision | No | — | Service price in USD per kWh. |


### `charged.weather_hourly`


**Purpose and grain:** Hourly weather observations. Grain: one row per timestamp. Primary key: `timestamp`.


| Column | PostgreSQL type | Nullable | Default | Description |
| --- | --- | --- | --- | --- |
| timestamp | timestamp with time zone | No | — | Hourly observation timestamp. |
| temp | double precision | No | — | Air temperature; consult source weather documentation for unit. |
| feelslike | double precision | No | — | Apparent/feels-like temperature; consult source weather documentation for unit. |
| humidity | double precision | No | — | Relative humidity measurement. |
| dew | double precision | No | — | Dew point; consult source weather documentation for unit. |
| precip | double precision | No | — | Precipitation measurement; consult source weather documentation for unit. |
| snow | integer | No | — | Snow measurement; consult source weather documentation for unit. |
| snowdepth | integer | No | — | Snow depth measurement; consult source weather documentation for unit. |
| preciptype | text | Yes | — | Precipitation type description. |
| windgust | double precision | No | — | Wind gust measurement; consult source weather documentation for unit. |
| windspeed | double precision | No | — | Wind speed measurement; consult source weather documentation for unit. |
| winddir | double precision | No | — | Wind direction measurement. |
| pressure | double precision | No | — | Atmospheric pressure; consult source weather documentation for unit. |
| visibility | double precision | No | — | Visibility measurement; consult source weather documentation for unit. |
| cloudcover | double precision | No | — | Cloud cover measurement. |
| solarradiation | double precision | No | — | Solar radiation measurement. |
| solarenergy | double precision | No | — | Solar energy measurement. |
| uvindex | integer | No | — | Ultraviolet index. |
| conditions | integer | No | — | Weather condition code or classification. |


### `charged.poi`


**Purpose and grain:** Point-of-interest records and geographic coordinates. Grain: one row per POI. Primary key: `poi_id`.


| Column | PostgreSQL type | Nullable | Default | Description |
| --- | --- | --- | --- | --- |
| poi_id | bigint | No | — | Point-of-interest identifier. |
| type | text | No | — | Point-of-interest type/category. |
| longitude | double precision | No | — | Longitude coordinate. |
| latitude | double precision | No | — | Latitude coordinate. |


### `charged.site_distances`


**Purpose and grain:** Pairwise distances between sites. Grain: one row per origin-site and neighbor-site pair. Primary key: (`site_id`, `neighbor_site_id`).


| Column | PostgreSQL type | Nullable | Default | Description |
| --- | --- | --- | --- | --- |
| site_id | bigint | No | — | CHARGED site identifier. |
| neighbor_site_id | bigint | No | — | Identifier of a neighboring site in the distance table. |
| distance_km | double precision | No | — | Distance between sites, in kilometers. |


### `charged.dataset_info`


**Purpose and grain:** Dataset-level metadata. Grain: one metadata record. Primary key: `info_id`.


| Column | PostgreSQL type | Nullable | Default | Description |
| --- | --- | --- | --- | --- |
| info_id | smallint | No | 1.0 | Dataset metadata record identifier. |
| city | text | No | — | City associated with the station. |
| country | text | No | — | Country associated with the station. |
| abbreviation | text | No | — | Dataset city/location abbreviation. |
| total_chargers | integer | No | — | Total charger count reported in dataset metadata. |
| total_sites | integer | No | — | Total site count reported in dataset metadata. |
| dbscan_eps | double precision | No | — | DBSCAN clustering epsilon parameter recorded in dataset metadata. |
| total_duration | double precision | No | — | Source metadata total duration; unit follows dataset metadata. |
| total_volume | double precision | No | — | Source metadata total energy/volume; unit follows dataset metadata. |
| avg_power | double precision | No | — | Source metadata average power; unit follows dataset metadata. |


## 4. AFDC analytical views



### 4.1 `analytics.vw_afdc_annual_inventory`

**Grain:** One row per snapshot year.
**Sources:** `afdc.station_snapshots`.

Calculates annual station counts, previous available snapshot-year counts using `LAG()`, net station change, and year-over-year growth percentage. It also sums reported Level 1, Level 2, and DC Fast EVSE counts and counts non-NULL reporting records for each equipment field.

| Output field | Definition |
|---|---|
| `snapshot_year` | Inventory snapshot year. |
| `station_count` | Number of station records in the year (`COUNT(*)`). |
| `previous_year_station_count` | Station count from the previous available snapshot year (`LAG`). |
| `net_station_change` | Current station count minus previous available year count. |
| `yoy_growth_pct` | Percentage change from previous available year, rounded to two decimals. |
| `level1_evse_count`, `level2_evse_count`, `dc_fast_evse_count` | Sum of the respective reported equipment-count fields. |
| `level1_reporting_count`, `level2_reporting_count`, `dc_fast_reporting_count` | Number of non-NULL records for each equipment field. |

**Interpretation:** Equipment sums ignore NULLs. Reporting counts measure field completeness, not equipment quantity. The first available year has NULL prior-year comparison metrics. `LAG()` compares to the previous available year, which need not be a consecutive calendar year.

### 4.2 `analytics.vw_afdc_state_inventory`

**Grain:** One row per snapshot year and state/state code.
**Sources:** `afdc.station_snapshots`.

Filters out records with NULL `state_code`, counts stations by year/state/state code, and calculates each state's share of the state-coded total for that year.

| Output field | Definition |
|---|---|
| `snapshot_year` | Inventory snapshot year. |
| `state_code`, `state` | State abbreviation/code and state name. |
| `station_count` | Number of records in the year/state group. |
| `national_state_coded_station_count` | Sum of state-level counts for that year. |
| `state_inventory_share_pct` | State count divided by state-coded total, multiplied by 100 and rounded to two decimals. |

**Interpretation:** The denominator excludes records with NULL state codes; it is not necessarily equal to the full annual inventory.

### 4.3 `analytics.vw_afdc_station_details`

**Grain:** One row per station per snapshot year.
**Source:** `afdc.station_snapshots`.

A curated projection of station identification, address, classification, access, equipment, network, ownership, facility, coordinates, dates, and data-quality columns. The view performs no additional aggregation, filtering, or calculated transformations. Source quality flags are retained for downstream analysis.




## 5. CHARGED analytical views



### 5.1 `analytics.vw_charged_site_performance`

**Grain:** One row per `site_id`.
**Sources:** `charged.sites`, `charged.chargers`, `charged.hourly_operations`.

Charger counts and hourly operations are aggregated independently by site, then left-joined to the site master table. The view calculates observed energy per registered charger, energy rank, network-wide observed energy, and network energy share.

| Output field | Definition |
|---|---|
| `site_id`, `latitude`, `longitude` | Site identifier and coordinates. |
| `charger_count` | Registered charger rows per site; defaults to zero when no charger match exists. |
| `charger_num_metadata` | Charger count from site metadata, retained separately. |
| `observation_count` | Number of hourly operational records. |
| `total_energy_kwh` | Sum of observed energy (`volume_kwh`). |
| `total_duration_hours` | Sum of observed duration. |
| `avg_energy_per_observation_kwh` | Mean energy per operational observation. |
| `avg_duration_per_observation_hours` | Mean duration per operational observation. |
| `avg_e_price_usd_per_kwh`, `avg_s_price_usd_per_kwh` | Mean energy and service prices. |
| `total_volume_metadata`, `total_duration_metadata`, `avg_power_metadata` | Site metadata measures, kept separate from observed operational aggregates. |
| `perimeter`, `area` | Site spatial metadata. |
| `energy_per_charger_kwh` | Observed cumulative energy divided by registered charger count. |
| `energy_rank` | Rank by observed total energy, descending, using `RANK()`. |
| `network_energy_total_kwh` | Sum of observed site energy across the network. |
| `network_energy_share_pct` | Site observed energy as a percentage of network observed energy. |

**Interpretation:** `energy_per_charger_kwh` is cumulative energy per registered charger over the observation period, not a utilization rate. Metadata totals are not interchangeable with operational sums. `RANK()` gives tied values the same rank and may leave gaps.

### 5.2 `analytics.vw_charged_temporal_patterns`

**Grain:** Mixed grain identified by `temporal_grain`: hourly (hour of day), weekly (ISO weekday), and monthly (year-month).
**Source:** `charged.hourly_operations`.
**Timezone:** `America/Los_Angeles`.

Timestamps are converted to Los Angeles local time before extracting temporal dimensions. Three independent aggregations are combined with `UNION ALL`.

| Output field | Definition |
|---|---|
| `temporal_grain` | `hourly`, `weekly`, or `monthly`. |
| `period_key` | Hour number, ISO weekday number (Monday=1), or month number. |
| `period_label` | Formatted hour, weekday name, or year-month label. |
| `observation_count` | Number of site-hour records in the group. |
| `active_site_count` | Number of distinct sites represented. |
| `active_day_count` | Number of distinct Los Angeles local dates represented. |
| `total_energy_kwh`, `total_duration_hours` | Total energy and duration for the group. |
| `avg_energy_per_observation_kwh`, `avg_duration_per_observation_hours` | Average energy and duration per observation. |
| `avg_daily_network_energy_kwh` | Group energy divided by distinct represented local dates. |

**Interpretation:** For hourly grain, average daily network energy means average network energy for that hour-of-day across represented dates. For weekly grain it is average daily network energy for that weekday; for monthly grain it is average daily network energy for that month. Interpret `period_key` together with `temporal_grain`.

### 5.3 `analytics.vw_charged_weather_impact`

**Grain:** One row per hourly weather timestamp.
**Sources:** `charged.weather_hourly`, `charged.hourly_operations`.
**Timezone:** `America/Los_Angeles` for derived local-time fields.

Weather rows retain the original timestamp and derive local timestamp/date/hour/weekday/year-month fields. Operational records are first aggregated by original timestamp to network-hour level, then joined to weather using an `INNER JOIN`.

The view retains weather measurements and adds `has_precipitation` (`TRUE` when `precip > 0`, `FALSE` when `precip = 0`, otherwise NULL), operational observation and reporting-site counts, total energy/duration, average energy/duration per site observation, and average energy/service prices.

**Interpretation:** The join retains only timestamps present in both datasets. The precipitation indicator is based on numeric `precip`, not `preciptype`. Associations in this view are observational and do not establish causation.

### 5.4 `analytics.vw_charged_spatial_intelligence`

**Grain:** One row per site.
**Sources:** `analytics.vw_charged_site_performance`, `charged.site_distances`.

The view enriches site performance with distance metrics. Self-pairs are excluded. It calculates the nearest neighbor using ascending distance with `neighbor_site_id` as a deterministic tie-breaker, plus average/minimum/maximum/population-standard-deviation distance and neighbor counts within 1, 2, and 5 km.

| Output field | Definition |
|---|---|
| Site performance columns | All columns inherited from `vw_charged_site_performance`. |
| `nearest_neighbor_site_id` | Identifier of the closest other site. |
| `nearest_neighbor_distance_km` | Distance to the closest other site, in km. |
| `neighbor_count` | Number of other sites represented in the distance table. |
| `avg_neighbor_distance_km` | Mean distance to other sites, in km. |
| `min_neighbor_distance_km`, `max_neighbor_distance_km` | Minimum and maximum distance to another site, in km. |
| `stddev_neighbor_distance_km` | Population standard deviation of neighbor distances. |
| `neighbors_within_1km`, `neighbors_within_2km`, `neighbors_within_5km` | Counts of other sites at or below each distance threshold. |

**Interpretation:** Radius counts are cumulative. Proximity metrics describe geographic distribution, not demand, accessibility, capacity adequacy, or underserved status.



## 6. Units, timezone, and interpretation notes

- **Energy:** Operational energy is measured in kWh where indicated by `volume_kwh` and the derived `_kwh` fields.
- **Duration:** Operational duration is measured in hours where indicated by `duration_hours` and derived `_hours` fields.
- **Pricing:** Energy and service price fields are expressed in USD per kWh.
- **Distance:** CHARGED site-to-site distances are expressed in kilometers.
- **Time zone:** CHARGED timestamps represent Los Angeles observations. Temporal extraction and local calendar grouping must use `America/Los_Angeles`, not the PostgreSQL session timezone or the analyst's local timezone.
- **AFDC snapshots:** Annual inventory counts describe records in each snapshot. A station disappearing from a later snapshot does not, by itself, prove a confirmed closure.
- **AFDC state shares:** State inventory shares use state-coded records as the denominator.
- **Missing values:** A NULL equipment count is not automatically equivalent to zero equipment.
- **Spatial interpretation:** Duplicate coordinates may represent legitimate co-located stations. Do not automatically remove records based only on coordinate duplication.
- **Weather interpretation:** Weather-operation relationships are observational. Correlation does not establish causation.
- **Source metadata vs. observed operations:** CHARGED site metadata totals and aggregated hourly operational totals are separate measures and should remain distinct in analysis.

## 7. Documentation coverage

This dictionary covers the eight source tables and seven analytical views represented in the supplied PostgreSQL column metadata export and the two supplied analytical-view SQL files. It documents schema structure and view calculation logic; source-specific coded-value enumerations and some physical measurement units require the original dataset codebooks where not explicit in field names or SQL.
