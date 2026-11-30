WITH snapshot_years AS (
    SELECT DISTINCT snapshot_year
    FROM afdc.station_snapshots
),

year_pairs AS (
    SELECT
        snapshot_year AS previous_year,
        LEAD(snapshot_year) OVER (
            ORDER BY snapshot_year
        ) AS current_year
    FROM snapshot_years
)

SELECT
    yp.previous_year,
    yp.current_year,

    (
        SELECT COUNT(*)
        FROM afdc.station_snapshots p
        INNER JOIN afdc.station_snapshots c
            ON p.station_id = c.station_id
        WHERE p.snapshot_year = yp.previous_year
          AND c.snapshot_year = yp.current_year
    ) AS retained_records,

    (
        SELECT COUNT(*)
        FROM afdc.station_snapshots c
        WHERE c.snapshot_year = yp.current_year
          AND NOT EXISTS (
              SELECT 1
              FROM afdc.station_snapshots p
              WHERE p.snapshot_year = yp.previous_year
                AND p.station_id = c.station_id
          )
    ) AS newly_recorded_ids,

    (
        SELECT COUNT(*)
        FROM afdc.station_snapshots p
        WHERE p.snapshot_year = yp.previous_year
          AND NOT EXISTS (
              SELECT 1
              FROM afdc.station_snapshots c
              WHERE c.snapshot_year = yp.current_year
                AND c.station_id = p.station_id
          )
    ) AS disappeared_ids,

    (
        SELECT COUNT(*)
        FROM afdc.station_snapshots p
        WHERE p.snapshot_year = yp.previous_year
    ) AS previous_year_records,

    (
        SELECT COUNT(*)
        FROM afdc.station_snapshots c
        WHERE c.snapshot_year = yp.current_year
    ) AS current_year_records,

    (
        SELECT COUNT(*)
        FROM afdc.station_snapshots c
        WHERE c.snapshot_year = yp.current_year
    ) -
    (
        SELECT COUNT(*)
        FROM afdc.station_snapshots p
        WHERE p.snapshot_year = yp.previous_year
    ) AS net_change,

    ROUND(
        100.0 * (
            SELECT COUNT(*)
            FROM afdc.station_snapshots p
            INNER JOIN afdc.station_snapshots c
                ON p.station_id = c.station_id
            WHERE p.snapshot_year = yp.previous_year
              AND c.snapshot_year = yp.current_year
        ) / NULLIF(
            (
                SELECT COUNT(*)
                FROM afdc.station_snapshots p
                WHERE p.snapshot_year = yp.previous_year
            ),
            0
        ),
        2
    ) AS retention_rate_pct

FROM year_pairs yp
WHERE yp.current_year IS NOT NULL
ORDER BY yp.previous_year;
