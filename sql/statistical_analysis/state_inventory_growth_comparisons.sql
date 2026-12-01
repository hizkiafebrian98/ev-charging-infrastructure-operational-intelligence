
-- State inventory growth comparisons
-- Source: analytics.vw_afdc_state_inventory
-- Original SQL: not recovered
-- Reconstructed from the documented analytical scope.

WITH state_inventory AS (
    SELECT
        snapshot_year,
        state_code,
        station_count
    FROM analytics.vw_afdc_state_inventory
    WHERE state_code IN (
        'AL', 'AK', 'AZ', 'AR', 'CA', 'CO', 'CT', 'DE',
        'FL', 'GA', 'HI', 'ID', 'IL', 'IN', 'IA', 'KS',
        'KY', 'LA', 'ME', 'MD', 'MA', 'MI', 'MN', 'MS',
        'MO', 'MT', 'NE', 'NV', 'NH', 'NJ', 'NM', 'NY',
        'NC', 'ND', 'OH', 'OK', 'OR', 'PA', 'RI', 'SC',
        'SD', 'TN', 'TX', 'UT', 'VT', 'VA', 'WA', 'WV',
        'WI', 'WY', 'DC'
    )
),

state_growth AS (
    SELECT
        snapshot_year,
        state_code,
        station_count,

        LAG(station_count) OVER (
            PARTITION BY state_code
            ORDER BY snapshot_year
        ) AS previous_year_count

    FROM state_inventory
)

SELECT
    snapshot_year,
    state_code,
    station_count,
    previous_year_count,

    station_count - previous_year_count AS net_change,

    ROUND(
        100.0 * (station_count - previous_year_count)
        / NULLIF(previous_year_count, 0),
        2
    ) AS yoy_growth_pct,

    RANK() OVER (
        PARTITION BY snapshot_year
        ORDER BY station_count - previous_year_count DESC
    ) AS growth_rank_by_net_change,

    RANK() OVER (
        PARTITION BY snapshot_year
        ORDER BY
            100.0 * (station_count - previous_year_count)
            / NULLIF(previous_year_count, 0) DESC
    ) AS growth_rank_by_percentage

FROM state_growth
WHERE previous_year_count IS NOT NULL
ORDER BY
    snapshot_year,
    growth_rank_by_net_change;
