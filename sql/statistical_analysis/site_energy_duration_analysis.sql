
-- ============================================================
-- SITE ENERGY AND DURATION ANALYSIS
-- ============================================================
-- Purpose:
--   Examine the relationship between recorded energy and
--   accumulated charging duration.
--
-- Sources:
--   charged.hourly_operations
--   analytics.vw_charged_site_performance
--
-- Status:
--   Reconstructed from documented analytical requirements.
--   Not verified as the original pgAdmin query.
-- ============================================================


-- 1. OBSERVATION-LEVEL ENERGY AND DURATION DATA
-- ------------------------------------------------------------
-- Extract all site-hour observations for statistical
-- analysis in Python.

SELECT
    site_id,
    timestamp,
    volume_kwh,
    duration_hours
FROM charged.hourly_operations
ORDER BY
    site_id,
    timestamp;


-- 2. OBSERVATION-LEVEL DESCRIPTIVE STATISTICS
-- ------------------------------------------------------------
-- Summarize energy and duration across all site-hour records.

SELECT
    COUNT(*) AS observation_count,

    COUNT(*) FILTER (
        WHERE volume_kwh IS NULL
    ) AS missing_energy_count,

    COUNT(*) FILTER (
        WHERE duration_hours IS NULL
    ) AS missing_duration_count,

    AVG(volume_kwh) AS avg_energy_kwh,
    AVG(duration_hours) AS avg_duration_hours,

    MIN(volume_kwh) AS minimum_energy_kwh,
    MAX(volume_kwh) AS maximum_energy_kwh,

    MIN(duration_hours) AS minimum_duration_hours,
    MAX(duration_hours) AS maximum_duration_hours

FROM charged.hourly_operations;


-- 3. OBSERVATION-LEVEL PEARSON CORRELATION
-- ------------------------------------------------------------
-- PostgreSQL calculates Pearson correlation directly.
-- The result can be compared with the Python calculation.

SELECT
    COUNT(*) AS observation_count,
    CORR(volume_kwh, duration_hours)
        AS pearson_energy_duration_correlation
FROM charged.hourly_operations
WHERE
    volume_kwh IS NOT NULL
    AND duration_hours IS NOT NULL;


-- 4. OBSERVATION-LEVEL ENERGY-DURATION GROUPING
-- ------------------------------------------------------------
-- Inspect the relationship between energy and duration
-- using descriptive duration categories.

SELECT
    CASE
        WHEN duration_hours = 0
            THEN 'Zero duration'
        WHEN duration_hours > 0
             AND duration_hours <= 0.5
            THEN '0 to 0.5 hours'
        WHEN duration_hours > 0.5
             AND duration_hours <= 1
            THEN '0.5 to 1 hour'
        WHEN duration_hours > 1
             AND duration_hours <= 2
            THEN '1 to 2 hours'
        ELSE 'More than 2 hours'
    END AS duration_category,

    COUNT(*) AS observation_count,
    AVG(volume_kwh) AS avg_energy_kwh,
    AVG(duration_hours) AS avg_duration_hours,
    SUM(volume_kwh) AS total_energy_kwh

FROM charged.hourly_operations
WHERE duration_hours IS NOT NULL
GROUP BY
    CASE
        WHEN duration_hours = 0
            THEN 'Zero duration'
        WHEN duration_hours > 0
             AND duration_hours <= 0.5
            THEN '0 to 0.5 hours'
        WHEN duration_hours > 0.5
             AND duration_hours <= 1
            THEN '0.5 to 1 hour'
        WHEN duration_hours > 1
             AND duration_hours <= 2
            THEN '1 to 2 hours'
        ELSE 'More than 2 hours'
    END
ORDER BY MIN(duration_hours);


-- 5. SITE-LEVEL ENERGY AND DURATION AGGREGATION
-- ------------------------------------------------------------
-- Aggregate operational records by site and calculate
-- the energy-to-duration ratio.
--
-- kWh / hours = kW
--
-- This is an aggregate ratio over the observation period,
-- not rated or instantaneous charger power.

SELECT
    site_id,
    observation_count,
    total_energy_kwh,
    total_duration_hours,

    total_energy_kwh
        / NULLIF(total_duration_hours, 0)
        AS observed_energy_duration_ratio_kw

FROM analytics.vw_charged_site_performance
WHERE total_duration_hours > 0
ORDER BY
    observed_energy_duration_ratio_kw DESC;


-- 6. SITE-LEVEL ENERGY-DURATION RATIO SUMMARY
-- ------------------------------------------------------------
-- Describe the distribution of the aggregate ratio among
-- sites with nonzero recorded duration.

WITH site_ratios AS (
    SELECT
        site_id,
        total_energy_kwh
            / NULLIF(total_duration_hours, 0)
            AS energy_duration_ratio_kw
    FROM analytics.vw_charged_site_performance
    WHERE total_duration_hours > 0
)
SELECT
    COUNT(*) AS eligible_site_count,

    AVG(energy_duration_ratio_kw)
        AS mean_energy_duration_ratio_kw,

    PERCENTILE_CONT(0.50)
        WITHIN GROUP (
            ORDER BY energy_duration_ratio_kw
        ) AS median_energy_duration_ratio_kw,

    MIN(energy_duration_ratio_kw)
        AS minimum_energy_duration_ratio_kw,

    MAX(energy_duration_ratio_kw)
        AS maximum_energy_duration_ratio_kw,

    STDDEV(energy_duration_ratio_kw)
        AS stddev_energy_duration_ratio_kw

FROM site_ratios;


-- 7. ZERO-DURATION SITE CHECK
-- ------------------------------------------------------------
-- Identify sites excluded from the site-level ratio
-- because their accumulated duration is zero.

SELECT
    site_id,
    charger_count,
    total_energy_kwh,
    total_duration_hours,
    observation_count
FROM analytics.vw_charged_site_performance
WHERE total_duration_hours = 0
ORDER BY site_id;


-- 8. ENERGY-DURATION CONSISTENCY CHECK
-- ------------------------------------------------------------
-- Identify records where one measure is zero while
-- the other is positive.

SELECT
    COUNT(*) FILTER (
        WHERE volume_kwh = 0
          AND duration_hours > 0
    ) AS zero_energy_positive_duration,

    COUNT(*) FILTER (
        WHERE volume_kwh > 0
          AND duration_hours = 0
    ) AS positive_energy_zero_duration,

    COUNT(*) FILTER (
        WHERE volume_kwh < 0
           OR duration_hours < 0
    ) AS records_with_negative_values

FROM charged.hourly_operations;
