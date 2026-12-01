
-- ============================================================
-- SITE ENERGY CONCENTRATION ANALYSIS
-- ============================================================
-- Purpose:
--   Quantify the concentration of observed energy across
--   CHARGED sites using ranked and cumulative contributions.
--
-- Source:
--   analytics.vw_charged_site_performance
--
-- Grain:
--   One row per site in the ranked output
--
-- Status:
--   Reconstructed from documented analytical requirements.
--   Not verified as the original pgAdmin query.
-- ============================================================


-- 1. RANK SITES BY ENERGY CONTRIBUTION
-- ------------------------------------------------------------
-- Calculate each site's share and cumulative share of
-- network energy.

WITH ranked_sites AS (
    SELECT
        site_id,
        total_energy_kwh,
        network_energy_share_pct,
        ROW_NUMBER() OVER (
            ORDER BY total_energy_kwh DESC, site_id
        ) AS energy_rank
    FROM analytics.vw_charged_site_performance
),
cumulative_contribution AS (
    SELECT
        site_id,
        total_energy_kwh,
        network_energy_share_pct,
        energy_rank,
        SUM(network_energy_share_pct) OVER (
            ORDER BY energy_rank
            ROWS BETWEEN UNBOUNDED PRECEDING
                     AND CURRENT ROW
        ) AS cumulative_energy_share_pct
    FROM ranked_sites
)
SELECT
    site_id,
    energy_rank,
    total_energy_kwh,
    network_energy_share_pct,
    cumulative_energy_share_pct
FROM cumulative_contribution
ORDER BY energy_rank;


-- 2. TOP-N ENERGY CONCENTRATION
-- ------------------------------------------------------------
-- Calculate the network energy share contributed by the
-- top 5, 10, and 20 sites.

WITH ranked_sites AS (
    SELECT
        site_id,
        total_energy_kwh,
        ROW_NUMBER() OVER (
            ORDER BY total_energy_kwh DESC, site_id
        ) AS energy_rank
    FROM analytics.vw_charged_site_performance
),
network_total AS (
    SELECT
        SUM(total_energy_kwh) AS network_energy_kwh
    FROM ranked_sites
)
SELECT
    COUNT(*) FILTER (
        WHERE energy_rank <= 5
    ) AS top_5_site_count,
    SUM(total_energy_kwh) FILTER (
        WHERE energy_rank <= 5
    ) AS top_5_energy_kwh,
    ROUND(
        (
            SUM(total_energy_kwh) FILTER (
                WHERE energy_rank <= 5
            ) / NULLIF(MAX(network_energy_kwh), 0)
        )::numeric * 100,
        2
    ) AS top_5_energy_share_pct,

    COUNT(*) FILTER (
        WHERE energy_rank <= 10
    ) AS top_10_site_count,
    SUM(total_energy_kwh) FILTER (
        WHERE energy_rank <= 10
    ) AS top_10_energy_kwh,
    ROUND(
        (
            SUM(total_energy_kwh) FILTER (
                WHERE energy_rank <= 10
            ) / NULLIF(MAX(network_energy_kwh), 0)
        )::numeric * 100,
        2
    ) AS top_10_energy_share_pct,

    COUNT(*) FILTER (
        WHERE energy_rank <= 20
    ) AS top_20_site_count,
    SUM(total_energy_kwh) FILTER (
        WHERE energy_rank <= 20
    ) AS top_20_energy_kwh,
    ROUND(
        (
            SUM(total_energy_kwh) FILTER (
                WHERE energy_rank <= 20
            ) / NULLIF(MAX(network_energy_kwh), 0)
        )::numeric * 100,
        2
    ) AS top_20_energy_share_pct
FROM ranked_sites
CROSS JOIN network_total;


-- 3. NUMBER OF SITES REQUIRED TO REACH ENERGY TARGETS
-- ------------------------------------------------------------
-- Identify the minimum number of highest-energy sites
-- needed to reach or exceed 50%, 75%, 90%, and 95%
-- of cumulative network energy.

WITH ranked_sites AS (
    SELECT
        site_id,
        total_energy_kwh,
        ROW_NUMBER() OVER (
            ORDER BY total_energy_kwh DESC, site_id
        ) AS energy_rank
    FROM analytics.vw_charged_site_performance
),
cumulative_contribution AS (
    SELECT
        site_id,
        energy_rank,
        SUM(total_energy_kwh) OVER (
            ORDER BY energy_rank
            ROWS BETWEEN UNBOUNDED PRECEDING
                     AND CURRENT ROW
        ) / NULLIF(SUM(total_energy_kwh) OVER (), 0)
            AS cumulative_energy_share
    FROM ranked_sites
),
targets AS (
    SELECT *
    FROM (
        VALUES
            (0.50::numeric, '50%'),
            (0.75::numeric, '75%'),
            (0.90::numeric, '90%'),
            (0.95::numeric, '95%')
    ) AS t(target_share, target_label)
)
SELECT
    t.target_label,
    MIN(c.energy_rank) AS sites_required,
    ROUND(
        (
            MIN(c.energy_rank)::numeric
            / NULLIF((SELECT COUNT(*) FROM ranked_sites), 0)
        ) * 100,
        2
    ) AS percentage_of_sites_required
FROM targets t
JOIN cumulative_contribution c
    ON c.cumulative_energy_share >= t.target_share
GROUP BY
    t.target_label,
    t.target_share
ORDER BY t.target_share;


-- 4. ENERGY CONTRIBUTION DISTRIBUTION
-- ------------------------------------------------------------
-- Describe the distribution of site-level energy shares.

SELECT
    COUNT(*) AS site_count,
    ROUND(
        AVG(network_energy_share_pct)::numeric,
        4
    ) AS mean_site_energy_share_pct,
    ROUND(
        PERCENTILE_CONT(0.50)
            WITHIN GROUP (
                ORDER BY network_energy_share_pct
            )::numeric,
        4
    ) AS median_site_energy_share_pct,
    ROUND(
        MIN(network_energy_share_pct)::numeric,
        4
    ) AS minimum_site_energy_share_pct,
    ROUND(
        MAX(network_energy_share_pct)::numeric,
        4
    ) AS maximum_site_energy_share_pct,
    ROUND(
        STDDEV(network_energy_share_pct)::numeric,
        4
    ) AS stddev_site_energy_share_pct
FROM analytics.vw_charged_site_performance;


-- 5. IDENTIFY ZERO-ENERGY SITES
-- ------------------------------------------------------------
-- List sites with no recorded energy during the observation
-- period. This identifies zero recorded energy, not
-- confirmed equipment failure or site closure.

SELECT
    site_id,
    charger_count,
    observation_count,
    total_energy_kwh,
    total_duration_hours
FROM analytics.vw_charged_site_performance
WHERE total_energy_kwh = 0
ORDER BY site_id;
