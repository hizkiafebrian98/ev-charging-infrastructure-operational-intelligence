
WITH comparison AS (
    SELECT
        previous.station_id AS previous_station_id,
        current.station_id AS current_station_id

    FROM (
        SELECT station_id
        FROM afdc.station_snapshots
        WHERE snapshot_year = 2025
    ) AS previous

    FULL OUTER JOIN (
        SELECT station_id
        FROM afdc.station_snapshots
        WHERE snapshot_year = 2026
    ) AS current

    USING (station_id)
)

SELECT
    COUNT(*) FILTER (
        WHERE previous_station_id IS NOT NULL
          AND current_station_id IS NOT NULL
    ) AS retained_records,

    COUNT(*) FILTER (
        WHERE previous_station_id IS NULL
          AND current_station_id IS NOT NULL
    ) AS newly_recorded_ids,

    COUNT(*) FILTER (
        WHERE previous_station_id IS NOT NULL
          AND current_station_id IS NULL
    ) AS disappeared_ids,

    COUNT(*) FILTER (
        WHERE previous_station_id IS NOT NULL
    ) AS previous_year_records,

    COUNT(*) FILTER (
        WHERE current_station_id IS NOT NULL
    ) AS current_year_records,

    COUNT(*) FILTER (
        WHERE current_station_id IS NOT NULL
    ) -
    COUNT(*) FILTER (
        WHERE previous_station_id IS NOT NULL
    ) AS net_change,

    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE previous_station_id IS NOT NULL
              AND current_station_id IS NOT NULL
        )
        / NULLIF(
            COUNT(*) FILTER (
                WHERE previous_station_id IS NOT NULL
            ),
            0
        ),
        2
    ) AS retention_rate_pct

FROM comparison;
