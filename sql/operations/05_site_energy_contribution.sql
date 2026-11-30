-- 1. Site-level energy contribution ranking

WITH site_energy AS (
    SELECT
        site_id,
        COUNT(*) AS observation_count,
        SUM(volume_kwh) AS total_energy_kwh,
        AVG(volume_kwh) AS avg_hourly_energy_kwh
    FROM charged.hourly_operations
    GROUP BY site_id
),

ranked_sites AS (
    SELECT
        site_id,
        observation_count,
        total_energy_kwh,
        avg_hourly_energy_kwh,

        RANK() OVER (
            ORDER BY total_energy_kwh DESC
        ) AS energy_rank,

        ROUND(
            (
                100.0 * total_energy_kwh
                / SUM(total_energy_kwh) OVER ()
            )::NUMERIC,
            2
        ) AS network_energy_share_pct

    FROM site_energy
)

SELECT
    site_id,
    energy_rank,
    observation_count,

    ROUND(total_energy_kwh::NUMERIC, 2)
        AS total_energy_kwh,

    ROUND(avg_hourly_energy_kwh::NUMERIC, 2)
        AS avg_hourly_energy_kwh,

    network_energy_share_pct

FROM ranked_sites
ORDER BY energy_rank;


-- 2. Energy concentration among top-contributing sites

WITH site_energy AS (
    SELECT
        site_id,
        SUM(volume_kwh) AS total_energy_kwh
    FROM charged.hourly_operations
    GROUP BY site_id
),

ranked_sites AS (
    SELECT
        site_id,
        total_energy_kwh,

        ROW_NUMBER() OVER (
            ORDER BY total_energy_kwh DESC
        ) AS energy_rank

    FROM site_energy
),

concentration AS (
    SELECT
        COUNT(*) AS total_sites,

        SUM(total_energy_kwh) AS network_energy_kwh,

        SUM(total_energy_kwh) FILTER (
            WHERE energy_rank <= 5
        ) AS top_5_energy,

        SUM(total_energy_kwh) FILTER (
            WHERE energy_rank <= 10
        ) AS top_10_energy,

        SUM(total_energy_kwh) FILTER (
            WHERE energy_rank <= 20
        ) AS top_20_energy

    FROM ranked_sites
)

SELECT
    total_sites,

    ROUND(network_energy_kwh::NUMERIC, 2)
        AS network_energy_kwh,

    ROUND(
        (100.0 * top_5_energy / network_energy_kwh)::NUMERIC,
        2
    ) AS top_5_share_pct,

    ROUND(
        (100.0 * top_10_energy / network_energy_kwh)::NUMERIC,
        2
    ) AS top_10_share_pct,

    ROUND(
        (100.0 * top_20_energy / network_energy_kwh)::NUMERIC,
        2
    ) AS top_20_share_pct

FROM concentration;