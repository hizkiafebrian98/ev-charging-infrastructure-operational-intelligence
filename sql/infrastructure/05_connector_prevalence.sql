
WITH connector_records AS (
    SELECT
        station_id,
        UNNEST(
            STRING_TO_ARRAY(
                TRIM(ev_connector_types),
                ' '
            )
        ) AS connector_type
    FROM afdc.station_snapshots
    WHERE snapshot_year = 2026
      AND ev_connector_types IS NOT NULL
),

connector_prevalence AS (
    SELECT
        connector_type,
        COUNT(DISTINCT station_id) AS station_count
    FROM connector_records
    GROUP BY connector_type
)

SELECT
    connector_type,
    station_count,

    ROUND(
        100.0 * station_count
        / (
            SELECT COUNT(*)
            FROM afdc.station_snapshots
            WHERE snapshot_year = 2026
        ),
        2
    ) AS inventory_prevalence_pct

FROM connector_prevalence
ORDER BY station_count DESC;
