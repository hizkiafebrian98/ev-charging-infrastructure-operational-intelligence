-- Annual inventory trends
-- Grain: one row per snapshot year

CREATE OR REPLACE VIEW analytics.vw_afdc_annual_inventory AS

WITH annual_inventory AS (
    SELECT
        snapshot_year,
        COUNT(*) AS station_count,

        SUM(ev_level1_evse_num) AS level1_evse_count,
        SUM(ev_level2_evse_num) AS level2_evse_count,
        SUM(ev_dc_fast_count) AS dc_fast_evse_count,

        COUNT(ev_level1_evse_num) AS level1_reporting_count,
        COUNT(ev_level2_evse_num) AS level2_reporting_count,
        COUNT(ev_dc_fast_count) AS dc_fast_reporting_count

    FROM afdc.station_snapshots
    GROUP BY snapshot_year
),

annual_growth AS (
    SELECT
        *,
        LAG(station_count) OVER (
            ORDER BY snapshot_year
        ) AS previous_year_station_count

    FROM annual_inventory
)

SELECT
    snapshot_year,
    station_count,

    previous_year_station_count,

    station_count - previous_year_station_count
        AS net_station_change,

    ROUND(
        (
            100.0 * (station_count - previous_year_station_count)
            / NULLIF(previous_year_station_count, 0)
        )::NUMERIC,
        2
    ) AS yoy_growth_pct,

    level1_evse_count,
    level2_evse_count,
    dc_fast_evse_count,

    level1_reporting_count,
    level2_reporting_count,
    dc_fast_reporting_count

FROM annual_growth;


-- 2. State-level inventory distribution
-- Grain: one row per snapshot year and state

CREATE OR REPLACE VIEW analytics.vw_afdc_state_inventory AS

WITH state_inventory AS (
    SELECT
        snapshot_year,
        state_code,
        state,
        COUNT(*) AS station_count

    FROM afdc.station_snapshots
    WHERE state_code IS NOT NULL
    GROUP BY
        snapshot_year,
        state_code,
        state
)

SELECT
    snapshot_year,
    state_code,
    state,
    station_count,

    SUM(station_count) OVER (
        PARTITION BY snapshot_year
    ) AS national_state_coded_station_count,

    ROUND(
        (
            100.0 * station_count
            / NULLIF(
                SUM(station_count) OVER (
                    PARTITION BY snapshot_year
                ),
                0
            )
        )::NUMERIC,
        2
    ) AS state_inventory_share_pct

FROM state_inventory;


-- 3. Station-level reporting details
-- Grain: one row per station per snapshot

CREATE OR REPLACE VIEW analytics.vw_afdc_station_details AS

SELECT
    station_id,
    snapshot_year,

    station_name,
    street_address,
    city,
    state,
    state_code,
    zip_code,
    country,

    fuel_type_code,
    status_code,

    groups_with_access_code,
    access_code,
    access_detail_code,
    restricted_access,

    ev_level1_evse_num,
    ev_level2_evse_num,
    ev_dc_fast_count,

    ev_network,
    ev_connector_types,
    ev_pricing,

    owner_type_code,
    facility_type,

    latitude,
    longitude,

    open_date,
    expected_date,
    date_last_confirmed,
    updated_at,

    zip_quality_flag,
    open_date_quality_flag,
    state_quality_flag,
    coordinate_quality_flag,
    coordinate_duplicate_flag

FROM afdc.station_snapshots;
