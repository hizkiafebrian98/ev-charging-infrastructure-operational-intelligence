
-- ============================================================
-- CHARGER COUNT AND ENERGY RELATIONSHIP
-- ============================================================
-- Purpose:
--   Prepare site-level infrastructure and operational
--   variables for statistical relationship analysis.
--
-- Source:
--   analytics.vw_charged_site_performance
--
-- Grain:
--   One row per site
--
-- Status:
--   Reconstructed from documented analytical requirements.
--   Not verified as the original pgAdmin query.
-- ============================================================


-- 1. EXTRACT SITE-LEVEL CHARGER AND ENERGY DATA
-- ------------------------------------------------------------
-- Prepare the core variables for correlation and regression
-- analysis in Python.

SELECT
    site_id,
    charger_count,
    total_energy_kwh,
    total_duration_hours,
    observation_count,
    energy_per_charger_kwh,
    energy_rank,
    network_energy_share_pct
FROM analytics.vw_charged_site_performance
ORDER BY site_id;


-- 2. DESCRIPTIVE STATISTICS
-- ------------------------------------------------------------
-- Examine the distribution of registered chargers and
-- observed energy across sites.

SELECT
    COUNT(*) AS site_count,

    AVG(charger_count) AS mean_charger_count,
    PERCENTILE_CONT(0.50)
        WITHIN GROUP (ORDER BY charger_count)
        AS median_charger_count,
    MIN(charger_count) AS minimum_charger_count,
    MAX(charger_count) AS maximum_charger_count,

    AVG(total_energy_kwh) AS mean_energy_kwh,
    PERCENTILE_CONT(0.50)
        WITHIN GROUP (ORDER BY total_energy_kwh)
        AS median_energy_kwh,
    MIN(total_energy_kwh) AS minimum_energy_kwh,
    MAX(total_energy_kwh) AS maximum_energy_kwh

FROM analytics.vw_charged_site_performance;


-- 3. DISTRIBUTION OF CHARGER COUNTS
-- ------------------------------------------------------------
-- Count sites by registered charger count.

SELECT
    charger_count,
    COUNT(*) AS site_count,
    ROUND(
        COUNT(*)::numeric
        / NULLIF(SUM(COUNT(*)) OVER (), 0) * 100,
        2
    ) AS percentage_of_sites,
    SUM(total_energy_kwh) AS combined_energy_kwh,
    AVG(total_energy_kwh) AS average_energy_per_site_kwh
FROM analytics.vw_charged_site_performance
GROUP BY charger_count
ORDER BY charger_count;


-- 4. CHARGER COUNT GROUPS
-- ------------------------------------------------------------
-- Create descriptive infrastructure-size categories
-- for comparing site-level energy distributions.

SELECT
    CASE
        WHEN charger_count = 1 THEN '1 charger'
        WHEN charger_count = 2 THEN '2 chargers'
        WHEN charger_count BETWEEN 3 AND 4 THEN '3-4 chargers'
        WHEN charger_count BETWEEN 5 AND 8 THEN '5-8 chargers'
        ELSE '9+ chargers'
    END AS charger_group,

    COUNT(*) AS site_count,
    AVG(charger_count) AS average_charger_count,
    AVG(total_energy_kwh) AS average_energy_kwh,
    PERCENTILE_CONT(0.50)
        WITHIN GROUP (ORDER BY total_energy_kwh)
        AS median_energy_kwh,
    SUM(total_energy_kwh) AS combined_energy_kwh

FROM analytics.vw_charged_site_performance
GROUP BY
    CASE
        WHEN charger_count = 1 THEN '1 charger'
        WHEN charger_count = 2 THEN '2 chargers'
        WHEN charger_count BETWEEN 3 AND 4 THEN '3-4 chargers'
        WHEN charger_count BETWEEN 5 AND 8 THEN '5-8 chargers'
        ELSE '9+ chargers'
    END
ORDER BY MIN(charger_count);


-- 5. PREPARE DATA FOR OUTLIER-SENSITIVITY ANALYSIS
-- ------------------------------------------------------------
-- Identify the highest-energy site and prepare a dataset
-- excluding that site for a separate Python comparison.
--
-- This does not remove the site from the primary analysis.

SELECT
    site_id,
    charger_count,
    total_energy_kwh,
    total_duration_hours,
    energy_per_charger_kwh,
    energy_rank
FROM analytics.vw_charged_site_performance
WHERE site_id <> 33
ORDER BY site_id;


-- 6. CHECK DATA COMPLETENESS FOR THE ANALYSIS
-- ------------------------------------------------------------

SELECT
    COUNT(*) AS total_sites,

    COUNT(*) FILTER (
        WHERE charger_count IS NULL
    ) AS missing_charger_count,

    COUNT(*) FILTER (
        WHERE total_energy_kwh IS NULL
    ) AS missing_energy,

    COUNT(*) FILTER (
        WHERE charger_count <= 0
    ) AS sites_with_nonpositive_charger_count,

    COUNT(*) FILTER (
        WHERE total_energy_kwh < 0
    ) AS sites_with_negative_energy

FROM analytics.vw_charged_site_performance;
