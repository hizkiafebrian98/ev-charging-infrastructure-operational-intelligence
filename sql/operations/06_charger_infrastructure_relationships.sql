WITH site_energy AS (
    SELECT
        site_id,
        SUM(volume_kwh) AS total_energy_kwh,
        COUNT(*) AS observation_count
    FROM charged.hourly_operations
    GROUP BY site_id
),

site_chargers AS (
    SELECT
        site_id,
        COUNT(*) AS charger_count
    FROM charged.chargers
    GROUP BY site_id
),

site_metrics AS (
    SELECT
        s.site_id,
        COALESCE(c.charger_count, 0) AS charger_count,
        e.total_energy_kwh,
        e.total_energy_kwh
            / NULLIF(c.charger_count, 0)
            AS energy_per_charger_kwh,
        e.observation_count

    FROM charged.sites s

    INNER JOIN site_energy e
        ON s.site_id = e.site_id

    LEFT JOIN site_chargers c
        ON s.site_id = c.site_id
)

SELECT
    COUNT(*) AS total_sites,

    ROUND(
        CORR(
            charger_count::DOUBLE PRECISION,
            total_energy_kwh
        )::NUMERIC,
        4
    ) AS pearson_chargers_vs_energy,

    ROUND(
        CORR(
            charger_count::DOUBLE PRECISION,
            total_energy_kwh
        )::NUMERIC,
        4
    ) AS pearson_chargers_vs_energy_check,

    ROUND(
        CORR(
            charger_count::DOUBLE PRECISION,
            energy_per_charger_kwh
        )::NUMERIC,
        4
    ) AS pearson_chargers_vs_energy_per_charger

FROM site_metrics;
