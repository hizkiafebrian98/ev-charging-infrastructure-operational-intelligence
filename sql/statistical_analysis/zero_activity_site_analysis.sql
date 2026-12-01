
-- ============================================================
-- ZERO-ACTIVITY SITE ANALYSIS
-- ============================================================
-- Purpose:
--   Identify sites with zero recorded energy and duration
--   across the CHARGED observation period.
--
-- Sources:
--   charged.sites
--   charged.hourly_operations
--   charged.chargers
--
-- Grain:
--   One row per site
--
-- Status:
--   Reconstructed from documented analytical requirements.
--   Not verified as the original pgAdmin query.
-- ============================================================


-- 1. SITE-LEVEL OPERATIONAL AGGREGATION
-- ------------------------------------------------------------
-- Aggregate energy and duration for every site.
-- Start from the site master table to retain sites even
-- if they have no matching operational observations.

WITH site_operations AS (
    SELECT
        s.site_id,

        COUNT(ho.timestamp) AS observation_count,

        COALESCE(SUM(ho.volume_kwh), 0)
            AS total_energy_kwh,

        COALESCE(SUM(ho.duration_hours), 0)
            AS total_duration_hours

    FROM charged.sites s
    LEFT JOIN charged.hourly_operations ho
        ON s.site_id = ho.site_id

    GROUP BY s.site_id
)
SELECT
    site_id,
    observation_count,
    total_energy_kwh,
    total_duration_hours
FROM site_operations
ORDER BY site_id;


-- 2. IDENTIFY ZERO-ENERGY AND ZERO-DURATION SITES
-- ------------------------------------------------------------
-- Identify sites with both total energy and duration
-- equal to zero across all available observations.

WITH site_operations AS (
    SELECT
        s.site_id,

        COUNT(ho.timestamp) AS observation_count,

        COALESCE(SUM(ho.volume_kwh), 0)
            AS total_energy_kwh,

        COALESCE(SUM(ho.duration_hours), 0)
            AS total_duration_hours

    FROM charged.sites s
    LEFT JOIN charged.hourly_operations ho
        ON s.site_id = ho.site_id

    GROUP BY s.site_id
)
SELECT
    site_id,
    observation_count,
    total_energy_kwh,
    total_duration_hours
FROM site_operations
WHERE
    total_energy_kwh = 0
    AND total_duration_hours = 0
ORDER BY site_id;


-- 3. ADD REGISTERED CHARGER COUNTS
-- ------------------------------------------------------------
-- Examine the registered infrastructure associated with
-- each zero-activity site.

WITH site_operations AS (
    SELECT
        s.site_id,

        COUNT(ho.timestamp) AS observation_count,

        COALESCE(SUM(ho.volume_kwh), 0)
            AS total_energy_kwh,

        COALESCE(SUM(ho.duration_hours), 0)
            AS total_duration_hours

    FROM charged.sites s
    LEFT JOIN charged.hourly_operations ho
        ON s.site_id = ho.site_id

    GROUP BY s.site_id
),
charger_counts AS (
    SELECT
        site_id,
        COUNT(*) AS charger_count
    FROM charged.chargers
    GROUP BY site_id
)
SELECT
    so.site_id,
    COALESCE(cc.charger_count, 0) AS charger_count,
    so.observation_count,
    so.total_energy_kwh,
    so.total_duration_hours

FROM site_operations so
LEFT JOIN charger_counts cc
    ON so.site_id = cc.site_id

WHERE
    so.total_energy_kwh = 0
    AND so.total_duration_hours = 0

ORDER BY so.site_id;


-- 4. CLASSIFY ALL SITES BY RECORDED ACTIVITY
-- ------------------------------------------------------------
-- Separate zero activity, partial activity, and positive
-- energy/duration records.

WITH site_operations AS (
    SELECT
        s.site_id,

        COUNT(ho.timestamp) AS observation_count,

        COALESCE(SUM(ho.volume_kwh), 0)
            AS total_energy_kwh,

        COALESCE(SUM(ho.duration_hours), 0)
            AS total_duration_hours

    FROM charged.sites s
    LEFT JOIN charged.hourly_operations ho
        ON s.site_id = ho.site_id

    GROUP BY s.site_id
)
SELECT
    CASE
        WHEN observation_count = 0
            THEN 'No operational observations'
        WHEN total_energy_kwh = 0
             AND total_duration_hours = 0
            THEN 'Zero energy and duration'
        WHEN total_energy_kwh = 0
             AND total_duration_hours > 0
            THEN 'Zero energy with positive duration'
        WHEN total_energy_kwh > 0
             AND total_duration_hours = 0
            THEN 'Positive energy with zero duration'
        ELSE 'Positive energy and duration'
    END AS activity_category,

    COUNT(*) AS site_count

FROM site_operations
GROUP BY
    CASE
        WHEN observation_count = 0
            THEN 'No operational observations'
        WHEN total_energy_kwh = 0
             AND total_duration_hours = 0
            THEN 'Zero energy and duration'
        WHEN total_energy_kwh = 0
             AND total_duration_hours > 0
            THEN 'Zero energy with positive duration'
        WHEN total_energy_kwh > 0
             AND total_duration_hours = 0
            THEN 'Positive energy with zero duration'
        ELSE 'Positive energy and duration'
    END
ORDER BY site_count DESC;


-- 5. CHECK TEMPORAL COVERAGE FOR ZERO-ACTIVITY SITES
-- ------------------------------------------------------------
-- Count distinct timestamps and compare against the
-- overall operational timestamp coverage.

WITH site_coverage AS (
    SELECT
        s.site_id,
        COUNT(DISTINCT ho.timestamp) AS observed_timestamps,
        COUNT(ho.timestamp) AS observation_count,
        COALESCE(SUM(ho.volume_kwh), 0)
            AS total_energy_kwh,
        COALESCE(SUM(ho.duration_hours), 0)
            AS total_duration_hours

    FROM charged.sites s
    LEFT JOIN charged.hourly_operations ho
        ON s.site_id = ho.site_id

    GROUP BY s.site_id
),
network_coverage AS (
    SELECT
        COUNT(DISTINCT timestamp) AS network_timestamp_count
    FROM charged.hourly_operations
)
SELECT
    sc.site_id,
    sc.observed_timestamps,
    nc.network_timestamp_count,
    sc.observation_count,
    sc.total_energy_kwh,
    sc.total_duration_hours

FROM site_coverage sc
CROSS JOIN network_coverage nc

WHERE
    sc.total_energy_kwh = 0
    AND sc.total_duration_hours = 0

ORDER BY sc.site_id;
