# Database Architecture

## 1. Purpose and scope

This document describes the PostgreSQL database architecture for the EV Charging Infrastructure & Operational Intelligence project.

It covers:
- schema organization;
- source-table responsibilities and grains;
- primary-key and foreign-key relationships;
- indexes created for common access paths;
- analytical-view dependencies;
- timestamp and timezone handling; and
- the database preparation workflow.

The database is organized into three schemas: `afdc`, `charged`, and `analytics`.

## 2. High-level architecture

The project uses two source datasets with different analytical roles:

- **AFDC:** multi-year US alternative-fuel station inventory snapshots. The project uses this source to examine inventory trends, state-level distribution, station attributes, equipment, access, and data quality.
- **CHARGED:** a Los Angeles charging-network dataset containing sites, chargers, hourly operations, weather, points of interest, pairwise site distances, and dataset metadata. The project uses it to examine site performance, temporal patterns, weather associations, and spatial proximity.

The `analytics` schema contains curated SQL views. These views provide reusable analytical datasets while leaving the source tables available for traceability and reconciliation.

```mermaid
flowchart TB
    subgraph AFDC["afdc schema"]
        A1["station_snapshots"]
    end

    subgraph CHARGED["charged schema"]
        C1["sites"]
        C2["chargers"]
        C3["hourly_operations"]
        C4["weather_hourly"]
        C5["site_distances"]
        C6["poi"]
        C7["dataset_info"]
    end

    subgraph ANALYTICS["analytics schema"]
        A2["vw_afdc_annual_inventory"]
        A3["vw_afdc_state_inventory"]
        A4["vw_afdc_station_details"]
        C8["vw_charged_site_performance"]
        C9["vw_charged_temporal_patterns"]
        C10["vw_charged_weather_impact"]
        C11["vw_charged_spatial_intelligence"]
    end

    A1 --> A2
    A1 --> A3
    A1 --> A4

    C1 --> C8
    C2 --> C8
    C3 --> C8

    C3 --> C9

    C3 --> C10
    C4 --> C10

    C8 --> C11
    C5 --> C11
```

**Dependency note:** `charged.poi` and `charged.dataset_info` are part of the loaded source layer but are not direct inputs to the seven analytical views listed above.

## 3. Schema responsibilities

| Schema | Responsibility | Objects |
|---|---|---|
| `afdc` | Stores AFDC station snapshot data and associated cleaned/quality-annotated fields. | 1 source table |
| `charged` | Stores CHARGED site, charger, operations, weather, POI, distance, and dataset metadata. | 7 source tables |
| `analytics` | Exposes curated datasets for downstream analysis and reporting. | 7 analytical views |

### 3.1 `afdc` schema

#### `afdc.station_snapshots`

**Grain:** One station per snapshot year.
**Primary key:** (`station_id`, `snapshot_year`).

This table stores repeated annual observations of AFDC station records. It contains station identification, address and administrative geography, station status and access, EVSE counts, network and connector information, pricing, ownership and facility attributes, coordinates, dates, and data-quality flags.

Raw date and ZIP/postal-code fields are retained alongside parsed or standardized fields where applicable. This supports traceability and allows quality decisions to be reviewed rather than silently discarding original values.

The table is the source for all three AFDC analytical views:
- `analytics.vw_afdc_annual_inventory`;
- `analytics.vw_afdc_state_inventory`; and
- `analytics.vw_afdc_station_details`.

### 3.2 `charged` schema

| Table | Grain | Primary key | Responsibility |
|---|---|---|---|
| `charged.sites` | One row per site | `site_id` | Site master attributes, coordinates, and source metadata |
| `charged.chargers` | One row per charger | `charger_id` | Registered chargers and their site association |
| `charged.hourly_operations` | One row per site and timestamp | (`site_id`, `timestamp`) | Hourly site-level energy, duration, and price observations |
| `charged.weather_hourly` | One row per timestamp | `timestamp` | Hourly weather measurements |
| `charged.site_distances` | One row per origin-site and neighbor-site pair | (`site_id`, `neighbor_site_id`) | Pairwise site distances in kilometers |
| `charged.poi` | One row per point of interest | `poi_id` | Point-of-interest records |
| `charged.dataset_info` | One metadata record | `info_id` | Dataset-level metadata |

#### Operational data relationship

`charged.sites` is the site master table. Charger and operational records are associated with it through `site_id`.

`charged.hourly_operations` is the central fact-like operational table. Each row identifies a site at a timestamp and records energy, duration, and price measures. Its timestamp also references the corresponding hourly weather record in `charged.weather_hourly`.

`charged.site_distances` stores directed origin-neighbor pairs. The dataset was checked for symmetry, so each pair has a corresponding reverse pair. Self-pairs are present in the source but are excluded from the analytical spatial metrics.

`charged.poi` and `charged.dataset_info` are retained as source/supporting tables. They are not currently joined into the seven analytical views.

## 4. Entity relationships and constraints

The following diagram represents the enforced primary-key and foreign-key relationships among source tables.

```mermaid
erDiagram
    SITES ||--o{ CHARGERS : has
    SITES ||--o{ HOURLY_OPERATIONS : records
    WEATHER_HOURLY ||--o{ HOURLY_OPERATIONS : timestamp
    SITES ||--o{ SITE_DISTANCES : origin
    SITES ||--o{ SITE_DISTANCES : neighbor

    SITES {
        integer site_id PK
    }
    CHARGERS {
        integer charger_id PK
        integer site_id FK
    }
    HOURLY_OPERATIONS {
        integer site_id PK, FK
        timestamptz timestamp PK, FK
    }
    WEATHER_HOURLY {
        timestamptz timestamp PK
    }
    SITE_DISTANCES {
        integer site_id PK, FK
        integer neighbor_site_id PK, FK
        double distance_km
    }
```

The diagram is a conceptual representation of the actual constraints. The database contains the following five foreign keys:

| Constraint | Referencing field | Referenced field |
|---|---|---|
| `fk_chargers_site` | `charged.chargers.site_id` | `charged.sites.site_id` |
| `fk_hourly_operations_site` | `charged.hourly_operations.site_id` | `charged.sites.site_id` |
| `fk_hourly_operations_weather` | `charged.hourly_operations.timestamp` | `charged.weather_hourly.timestamp` |
| `fk_site_distances_neighbor` | `charged.site_distances.neighbor_site_id` | `charged.sites.site_id` |
| `fk_site_distances_site` | `charged.site_distances.site_id` | `charged.sites.site_id` |

All five foreign-key constraints were inspected and have `convalidated = true`.

The AFDC primary key is composite because the same station can appear in multiple annual snapshots. The CHARGED operational and distance tables also use composite keys to preserve their respective site-time and site-pair grains.

## 5. Indexing strategy

The following indexes were created and verified:

| Table | Indexed columns | Analytical/access purpose |
|---|---|---|
| `afdc.station_snapshots` | (`state_code`, `snapshot_year`) | Supports state- and snapshot-year filtering |
| `charged.chargers` | (`site_id`) | Supports charger aggregation and site joins |
| `charged.hourly_operations` | (`site_id`, `timestamp`) | Supports site-level operational access and time-based filtering |
| `charged.site_distances` | (`neighbor_site_id`) | Supports lookups by neighboring site |

Primary-key and foreign-key constraints provide the database's integrity structure. The listed indexes supplement that structure for common query patterns. Indexes should be evaluated against actual query plans and workload before adding more.

PostgreSQL `ANALYZE` was run after loading and index preparation to refresh planner statistics.

## 6. Analytical-view architecture

The `analytics` schema contains seven views. They are logical, queryable transformations over the source tables rather than separately stored copies of the underlying records.

### 6.1 AFDC view layer

| View | Source | Grain | Main purpose |
|---|---|---|---|
| `vw_afdc_annual_inventory` | `afdc.station_snapshots` | Snapshot year | Annual station counts, growth, EVSE totals, and reporting coverage |
| `vw_afdc_state_inventory` | `afdc.station_snapshots` | Snapshot year and state | State inventory counts and share of state-coded records |
| `vw_afdc_station_details` | `afdc.station_snapshots` | Station and snapshot year | Curated station attributes and quality flags |

### 6.2 CHARGED view layer

| View | Source | Grain | Main purpose |
|---|---|---|---|
| `vw_charged_site_performance` | `charged.sites`, `charged.chargers`, `charged.hourly_operations` | Site | Charger counts, operational aggregates, energy ranking, and network share |
| `vw_charged_temporal_patterns` | `charged.hourly_operations` | Hour of day, weekday, or month | Hourly, weekly, and monthly operating patterns |
| `vw_charged_weather_impact` | `charged.weather_hourly`, `charged.hourly_operations` | Hourly timestamp | Weather measurements joined to network-level operational aggregates |
| `vw_charged_spatial_intelligence` | `vw_charged_site_performance`, `charged.site_distances` | Site | Nearest-neighbor, distance-distribution, and radius-based neighbor metrics |

### 6.3 View dependency details

**AFDC**
- `vw_afdc_annual_inventory` aggregates station records by `snapshot_year`, uses `LAG()` for prior available snapshot comparisons, and calculates equipment totals and non-NULL reporting counts.
- `vw_afdc_state_inventory` excludes NULL `state_code` records before calculating state counts and state-coded inventory shares.
- `vw_afdc_station_details` selects a curated set of source columns without additional aggregation.

**CHARGED**
- `vw_charged_site_performance` aggregates chargers and hourly operations independently by `site_id` before joining them to the site table. This prevents charger-to-operation row multiplication.
- `vw_charged_temporal_patterns` converts operational timestamps to `America/Los_Angeles`, calculates hourly, ISO-weekday, and monthly aggregates, and combines them with `UNION ALL`.
- `vw_charged_weather_impact` aggregates operations by original timestamp before joining to weather. This avoids joining each weather row directly to all site-level records without first aggregating the network.
- `vw_charged_spatial_intelligence` excludes self-pairs from distance calculations, ranks neighbors by distance, and joins spatial metrics to site performance.

## 7. Timestamp and timezone design

CHARGED operational and weather timestamps are stored as PostgreSQL `timestamp with time zone` (`timestamptz`).

The underlying observations represent Los Angeles local activity. For calendar and clock-time analysis, the SQL views explicitly convert timestamps using:

```sql
timestamp AT TIME ZONE 'America/Los_Angeles'
```

This conversion is used before extracting:
- local date;
- hour of day;
- ISO weekday;
- weekday label; and
- year-month.

The PostgreSQL session timezone can affect how `timestamptz` values are displayed in query results. Displayed session-local timestamps should not be mistaken for the intended analytical timezone. Daylight-saving transitions are handled through the named Los Angeles timezone.

## 8. Data preparation and database workflow

The database workflow completed in Phase 4 can be summarized as:

1. Load the AFDC and CHARGED source tables into their respective schemas.
2. Inspect table dimensions, column metadata, missingness, and key fields.
3. Define and validate primary-key and foreign-key constraints.
4. Create and verify indexes for selected join/filter access paths.
5. Run PostgreSQL `ANALYZE`.
6. Create the seven analytical views in the `analytics` schema.
7. Validate view grains, uniqueness, source-to-view totals, and analytical calculations.
8. Record known data-quality exceptions and interpretation limitations in project documentation.

The analytical view definitions are maintained in:
- `sql/analytics/01_create_afdc_views.sql`;
- `sql/analytics/02_create_charged_views.sql`.

Validation outcomes are documented in `docs/sql/validation_results.md`. Column definitions and view-level field documentation are maintained in `docs/data_dictionary.md`.

## 9. Architecture decisions and limitations

### 9.1 Separate source and analytics schemas

Keeping source tables separate from analytical views preserves a clear distinction between loaded data and derived analytical structures. It also makes it easier to trace a metric back to its source.

### 9.2 Preserve source and metadata measures separately

CHARGED site metadata totals are not substituted for aggregates calculated from hourly operational observations. Both are retained because they represent different source measures and may have different coverage or definitions.

### 9.3 Aggregate before joining

Charger counts and operational metrics are aggregated independently before joining in the site performance view. Network operations are aggregated by timestamp before joining to weather. These design choices avoid unintended row multiplication and inflated sums.

### 9.4 Explicit local-time conversion

All CHARGED temporal dimensions use `America/Los_Angeles`. This avoids accidental dependence on the database session timezone and preserves local calendar interpretation across daylight-saving changes.

### 9.5 Spatial proximity is not demand or adequacy

The spatial view measures geographic relationships among the 229 CHARGED sites. It does not include the external demand, population, traffic, or capacity evidence needed to establish whether a location is underserved.

### 9.6 Supporting tables not yet integrated into analytical views

`charged.poi` and `charged.dataset_info` remain available in the source schema but are not direct dependencies of the seven current analytical views. Their inclusion in future analyses would require a clearly defined analytical question and appropriate join logic.

## 10. Architecture conclusion

The database separates two source domains, preserves their source-level grains, enforces the inspected relational constraints, and exposes seven reusable analytical views through a dedicated analytics schema.

The architecture is ready to support downstream statistical analysis and BI modelling. The documented limitations remain important: AFDC snapshot changes do not prove station closures, coordinate duplicates may be legitimate co-locations, CHARGED temporal analysis must use Los Angeles local time, and spatial proximity or weather correlation must not be overinterpreted.
