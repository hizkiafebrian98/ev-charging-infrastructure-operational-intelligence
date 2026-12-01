
-- AFDC station inventory retention and turnover
-- Period: consecutive annual snapshots, 2020–2026
-- Original SQL text: not recovered; reconstructed.

WITH annual_ids AS (
    SELECT DISTINCT
        snapshot_year,
        station_id
    FROM afdc.station_snapshots
),

year_pairs AS (
    SELECT
        snapshot_year AS current_year,
        snapshot_year - 1 AS previous_year
    FROM annual_ids
    GROUP BY snapshot_year
    HAVING snapshot_year > 2020
),

retention AS (
    SELECT
        p.current_year,
        p.previous_year,

        COUNT(DISTINCT previous.station_id)
            AS previous_year_ids,

        COUNT(DISTINCT current.station_id)
            AS current_year_ids,

        COUNT(DISTINCT previous.station_id)
            FILTER (
                WHERE current.station_id IS NOT NULL
            ) AS retained_ids,

        COUNT(DISTINCT current.station_id)
            FILTER (
                WHERE previous.station_id IS NULL
            ) AS newly_recorded_ids,

        COUNT(DISTINCT previous.station_id)
            FILTER (
                WHERE current.station_id IS NULL
            ) AS disappeared_ids

    FROM year_pairs p

    LEFT JOIN annual_ids previous
        ON previous.snapshot_year = p.previous_year

    FULL JOIN annual_ids current
        ON current.snapshot_year = p.current_year
        AND current.station_id = previous.station_id

    GROUP BY
        p.current_year,
        p.previous_year
)

SELECT
    current_year,
    previous_year,
    previous_year_ids,
    current_year_ids,
    retained_ids,
    newly_recorded_ids,
    disappeared_ids,

    ROUND(
        100.0 * retained_ids
        / NULLIF(previous_year_ids, 0),
        2
    ) AS retention_pct,

    current_year_ids - previous_year_ids AS net_inventory_change

FROM retention
ORDER BY current_year;
