
-- ============================================================
-- CHARGED SITE PERFORMANCE ANALYSIS
-- ============================================================
-- Purpose:
--   Examine site-level operational performance and energy
--   contribution across the CHARGED charging network.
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


-- 1. SITE-LEVEL PERFORMANCE OVERVIEW
-- ------------------------------------------------------------
-- Retrieve the main operational and energy performance
-- indicators for every site.

SELECT
    site_id,
    charger_count,
    charger_num_metadata,
    observation_count,
    total_energy_kwh,
    total_duration_hours,
    avg_energy_per_observation_kwh,
    avg_duration_per_observation_hours,
    avg_e_price_usd_per_kwh,
    avg_s_price_usd_per_kwh,
    energy_per_charger_kwh,
    energy_rank,
    network_energy_share_pct
FROM analytics.vw_charged_site_performance
ORDER BY
    energy_rank,
    site_id;


-- 2. NETWORK-LEVEL PERFORMANCE SUMMARY
-- ------------------------------------------------------------
-- Summarize network energy, duration, observations, and
-- site-level performance distribution.

SELECT
    COUNT(*) AS site_count,
    SUM(observation_count) AS total_observations,
    SUM(total_energy_kwh) AS network_total_energy_kwh,
    SUM(total_duration_hours) AS network_total_duration_hours,
    AVG(total_energy_kwh) AS avg_site_energy_kwh,
    PERCENTILE_CONT(0.50)
        WITHIN GROUP (ORDER BY total_energy_kwh)
        AS median_site_energy_kwh,
    MIN(total_energy_kwh) AS minimum_site_energy_kwh,
    MAX(total_energy_kwh) AS maximum_site_energy_kwh,
    STDDEV(total_energy_kwh) AS site_energy_stddev_kwh
FROM analytics.vw_charged_site_performance;


-- 3. TOP 10 SITES BY TOTAL ENERGY
-- ------------------------------------------------------------
-- Identify the ten highest-energy-contributing sites.
-- ROW_NUMBER ensures exactly ten rows where at least
-- ten sites are available, with deterministic tie-breaking.

SELECT
    site_id,
    charger_count,
    total_energy_kwh,
    network_energy_share_pct,
    energy_per_charger_kwh,
    ROW_NUMBER() OVER (
        ORDER BY total_energy_kwh DESC, site_id ASC
    ) AS performance_position
FROM analytics.vw_charged_site_performance
ORDER BY
    total_energy_kwh DESC,
    site_id ASC
LIMIT 10;


-- 4. SITE-LEVEL PERFORMANCE DISTRIBUTION
-- ------------------------------------------------------------
-- Classify sites into energy contribution groups.
-- These thresholds are descriptive categories, not
-- externally defined performance standards.

SELECT
    CASE
        WHEN network_energy_share_pct >= 5
            THEN 'Very high contribution (>= 5%)'
        WHEN network_energy_share_pct >= 2
            THEN 'High contribution (2% to < 5%)'
        WHEN network_energy_share_pct >= 0.5
            THEN 'Moderate contribution (0.5% to < 2%)'
        ELSE 'Low contribution (< 0.5%)'
    END AS contribution_category,
    COUNT(*) AS site_count,
    SUM(total_energy_kwh) AS total_energy_kwh,
    AVG(total_energy_kwh) AS avg_site_energy_kwh,
    SUM(network_energy_share_pct)
        AS combined_network_energy_share_pct
FROM analytics.vw_charged_site_performance
GROUP BY
    CASE
        WHEN network_energy_share_pct >= 5
            THEN 'Very high contribution (>= 5%)'
        WHEN network_energy_share_pct >= 2
            THEN 'High contribution (2% to < 5%)'
        WHEN network_energy_share_pct >= 0.5
            THEN 'Moderate contribution (0.5% to < 2%)'
        ELSE 'Low contribution (< 0.5%)'
    END
ORDER BY
    MIN(network_energy_share_pct) DESC;


-- 5. CHARGER-LEVEL ENERGY PERFORMANCE
-- ------------------------------------------------------------
-- Compare total energy against registered charger counts.
-- Sites with zero chargers are excluded from the ratio
-- comparison to avoid division by zero.

SELECT
    site_id,
    charger_count,
    total_energy_kwh,
    energy_per_charger_kwh,
    energy_rank,
    network_energy_share_pct
FROM analytics.vw_charged_site_performance
WHERE charger_count > 0
ORDER BY
    energy_per_charger_kwh DESC NULLS LAST,
    site_id;


-- 6. SITE PERFORMANCE DATA QUALITY CHECK
-- ------------------------------------------------------------
-- Identify missing or potentially inconsistent performance
-- fields for further investigation.

SELECT
    COUNT(*) AS total_sites,
    COUNT(*) FILTER (
        WHERE total_energy_kwh IS NULL
    ) AS sites_missing_energy,
    COUNT(*) FILTER (
        WHERE total_duration_hours IS NULL
    ) AS sites_missing_duration,
    COUNT(*) FILTER (
        WHERE charger_count = 0
    ) AS sites_without_registered_chargers,
    COUNT(*) FILTER (
        WHERE total_energy_kwh = 0
    ) AS zero_energy_sites,
    COUNT(*) FILTER (
        WHERE total_duration_hours = 0
    ) AS zero_duration_sites,
    COUNT(*) FILTER (
        WHERE energy_per_charger_kwh IS NULL
    ) AS sites_missing_energy_per_charger
FROM analytics.vw_charged_site_performance;
