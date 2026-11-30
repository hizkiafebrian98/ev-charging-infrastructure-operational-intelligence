
WITH state_inventory AS (
    SELECT
        state_code,
        COUNT(*) AS station_count
    FROM afdc.station_snapshots
    WHERE snapshot_year = 2026
      AND state_code IS NOT NULL
    GROUP BY state_code
)

SELECT
    state_code,
    station_count,

    ROUND(
        100.0 * station_count
        / SUM(station_count) OVER (),
        2
    ) AS national_share_pct,

    RANK() OVER (
        ORDER BY station_count DESC
    ) AS state_rank

FROM state_inventory
ORDER BY station_count DESC;
