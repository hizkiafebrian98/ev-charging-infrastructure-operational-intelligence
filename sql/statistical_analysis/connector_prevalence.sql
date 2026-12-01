
-- AFDC connector prevalence
-- Snapshot: 2026
-- Original SQL text: not recovered; reconstructed.

WITH connector_records AS (
    SELECT
        station_id,
        UPPER(TRIM(connector)) AS connector_type
    FROM analytics.vw_afdc_station_details
    CROSS JOIN LATERAL
        REGEXP_SPLIT_TO_TABLE(
            COALESCE(ev_connector_types, ''),
            '[[:space:];,]+'
        ) AS connector
    WHERE snapshot_year = 2026
),

distinct_station_connectors AS (
    SELECT DISTINCT
        station_id,
        connector_type
    FROM connector_records
    WHERE connector_type <> ''
),

connector_counts AS (
    SELECT
        connector_type,
        COUNT(*) AS station_records
    FROM distinct_station_connectors
    GROUP BY connector_type
),

snapshot_total AS (
    SELECT COUNT(DISTINCT station_id) AS total_stations
    FROM analytics.vw_afdc_station_details
    WHERE snapshot_year = 2026
)

SELECT
    c.connector_type,
    c.station_records,
    t.total_stations,
    ROUND(
        100.0 * c.station_records
        / NULLIF(t.total_stations, 0),
        2
    ) AS station_record_prevalence_pct
FROM connector_counts c
CROSS JOIN snapshot_total t
ORDER BY
    c.station_records DESC,
    c.connector_type;
