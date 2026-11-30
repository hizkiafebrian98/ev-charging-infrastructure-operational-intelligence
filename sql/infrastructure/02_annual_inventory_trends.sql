WITH annual_inventory AS (
    SELECT
        snapshot_year,
        COUNT(*) AS station_count
    FROM afdc.station_snapshots
    GROUP BY snapshot_year
)

SELECT
    snapshot_year,
    station_count,

    LAG(station_count) OVER (
        ORDER BY snapshot_year
    ) AS previous_year_count,

    station_count - LAG(station_count) OVER (
        ORDER BY snapshot_year
    ) AS net_change,

    ROUND(
        100.0 * (
            station_count - LAG(station_count) OVER (
                ORDER BY snapshot_year
            )
        ) / NULLIF(
            LAG(station_count) OVER (
                ORDER BY snapshot_year
            ),
            0
        ),
        2
    ) AS yoy_growth_pct

FROM annual_inventory
ORDER BY snapshot_year;
