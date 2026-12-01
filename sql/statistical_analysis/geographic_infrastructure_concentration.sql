
-- Geographic infrastructure concentration
-- Source: analytics.vw_afdc_state_inventory
-- Geographic universe: 50 US states + Washington, DC
-- Original query text: not recovered
-- This is a reconstruction of the documented methodology.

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

ranked_inventory AS (
    SELECT
        snapshot_year,
        state_code,
        station_count,

        ROW_NUMBER() OVER (
            PARTITION BY snapshot_year
            ORDER BY station_count, state_code
        ) AS ascending_rank,

        RANK() OVER (
            PARTITION BY snapshot_year
            ORDER BY station_count DESC
        ) AS descending_rank,

        SUM(station_count) OVER (
            PARTITION BY snapshot_year
        ) AS total_state_inventory

    FROM state_inventory
),

annual_concentration AS (
    SELECT
        snapshot_year,
        MAX(total_state_inventory) AS total_state_inventory,

        SUM(
            (2 * ascending_rank - 51) * station_count
        )::numeric
        /
        (51 * MAX(total_state_inventory)) AS gini_coefficient,

        SUM(
            CASE WHEN descending_rank <= 5
                 THEN station_count ELSE 0 END
        ) AS top_5_inventory,

        SUM(
            CASE WHEN descending_rank <= 10
                 THEN station_count ELSE 0 END
        ) AS top_10_inventory,

        SUM(
            CASE WHEN state_code = 'CA'
                 THEN station_count ELSE 0 END
        ) AS california_inventory

    FROM ranked_inventory
    GROUP BY snapshot_year
)

SELECT
    snapshot_year,
    total_state_inventory,

    ROUND(gini_coefficient, 4) AS gini_coefficient,

    top_5_inventory,

    ROUND(
        100.0 * top_5_inventory
        / NULLIF(total_state_inventory, 0),
        2
    ) AS top_5_share_pct,

    top_10_inventory,

    ROUND(
        100.0 * top_10_inventory
        / NULLIF(total_state_inventory, 0),
        2
    ) AS top_10_share_pct,

    california_inventory,

    ROUND(
        100.0 * california_inventory
        / NULLIF(total_state_inventory, 0),
        2
    ) AS california_share_pct

FROM annual_concentration
ORDER BY snapshot_year;
