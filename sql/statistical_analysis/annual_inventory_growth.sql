
-- Annual AFDC station inventory
-- Source: analytics.vw_afdc_annual_inventory
-- Purpose: Retrieve annual station counts.

SELECT
    snapshot_year,
    station_count
FROM analytics.vw_afdc_annual_inventory
ORDER BY snapshot_year;


-- Annual inventory growth
-- Source: afdc.station_snapshots
-- Purpose: Calculate annual net change and YoY growth.

WITH annual_inventory AS (
    SELECT
        snapshot_year,
        COUNT(*) AS station_count
    FROM afdc.station_snapshots
    GROUP BY snapshot_year
),

annual_growth AS (
    SELECT
        snapshot_year,
        station_count,
        LAG(station_count) OVER (
            ORDER BY snapshot_year
        ) AS previous_year_count
    FROM annual_inventory
)

SELECT
    snapshot_year,
    station_count,
    previous_year_count,
    station_count - previous_year_count AS net_change,

    ROUND(
        100.0 * (station_count - previous_year_count)
        / NULLIF(previous_year_count, 0),
        2
    ) AS yoy_growth_pct

FROM annual_growth
ORDER BY snapshot_year;
