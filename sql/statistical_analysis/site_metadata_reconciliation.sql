
-- ============================================================
-- SITE METADATA RECONCILIATION
-- ============================================================
-- Purpose:
--   Compare source site metadata with independently
--   aggregated hourly operational metrics.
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


-- 1. SITE-LEVEL METADATA AND OPERATIONAL COMPARISON
-- ------------------------------------------------------------
-- Compare metadata totals against observed operational totals.

SELECT
    site_id,

    total_volume_metadata,
    total_energy_kwh,

    total_volume_metadata - total_energy_kwh
        AS volume_difference_kwh,

    total_volume_metadata
        / NULLIF(total_energy_kwh, 0)
        AS volume_metadata_to_observed_ratio,

    total_duration_metadata,
    total_duration_hours,

    total_duration_metadata - total_duration_hours
        AS duration_difference_hours,

    total_duration_metadata
        / NULLIF(total_duration_hours, 0)
        AS duration_metadata_to_observed_ratio,

    avg_power_metadata,

    total_energy_kwh
        / NULLIF(total_duration_hours, 0)
        AS observed_energy_duration_ratio_kw

FROM analytics.vw_charged_site_performance
ORDER BY site_id;


-- 2. NETWORK-LEVEL TOTAL VOLUME RECONCILIATION
-- ------------------------------------------------------------
-- Compare summed site metadata volume against hourly
-- observed network energy.

SELECT
    SUM(total_volume_metadata)
        AS total_metadata_volume_kwh,

    SUM(total_energy_kwh)
        AS total_observed_energy_kwh,

    SUM(total_volume_metadata)
        - SUM(total_energy_kwh)
        AS absolute_difference_kwh,

    SUM(total_volume_metadata)
        / NULLIF(SUM(total_energy_kwh), 0)
        AS metadata_to_observed_ratio,

    ROUND(
        (
            (
                SUM(total_volume_metadata)
                / NULLIF(SUM(total_energy_kwh), 0)
            ) - 1
        )::numeric * 100,
        2
    ) AS percentage_difference

FROM analytics.vw_charged_site_performance;


-- 3. SITE-LEVEL METADATA VOLUME COMPARISON CATEGORIES
-- ------------------------------------------------------------
-- Count sites where metadata volume is greater than,
-- equal to, or lower than observed hourly energy.

SELECT
    CASE
        WHEN total_volume_metadata > total_energy_kwh
            THEN 'Metadata greater than observed'
        WHEN total_volume_metadata = total_energy_kwh
            THEN 'Metadata equals observed'
        WHEN total_volume_metadata < total_energy_kwh
            THEN 'Metadata lower than observed'
        ELSE 'Unclassified'
    END AS reconciliation_category,

    COUNT(*) AS site_count,

    AVG(
        total_volume_metadata - total_energy_kwh
    ) AS average_difference_kwh

FROM analytics.vw_charged_site_performance
GROUP BY
    CASE
        WHEN total_volume_metadata > total_energy_kwh
            THEN 'Metadata greater than observed'
        WHEN total_volume_metadata = total_energy_kwh
            THEN 'Metadata equals observed'
        WHEN total_volume_metadata < total_energy_kwh
            THEN 'Metadata lower than observed'
        ELSE 'Unclassified'
    END
ORDER BY site_count DESC;


-- 4. METADATA-TO-OBSERVED VOLUME RATIO DISTRIBUTION
-- ------------------------------------------------------------
-- Examine variation in the ratio across sites with
-- nonzero observed energy.

WITH volume_ratios AS (
    SELECT
        site_id,
        total_volume_metadata
            / NULLIF(total_energy_kwh, 0)
            AS volume_ratio
    FROM analytics.vw_charged_site_performance
    WHERE total_energy_kwh > 0
)
SELECT
    COUNT(*) AS eligible_site_count,

    AVG(volume_ratio) AS mean_ratio,

    PERCENTILE_CONT(0.50)
        WITHIN GROUP (ORDER BY volume_ratio)
        AS median_ratio,

    MIN(volume_ratio) AS minimum_ratio,
    MAX(volume_ratio) AS maximum_ratio,

    STDDEV(volume_ratio) AS ratio_stddev

FROM volume_ratios;


-- 5. METADATA AVG_POWER RECONCILIATION
-- ------------------------------------------------------------
-- Compare metadata average power with the ratio of
-- observed energy to observed duration.
--
-- Only sites with positive duration are included.

WITH power_comparison AS (
    SELECT
        site_id,
        avg_power_metadata,

        total_energy_kwh
            / NULLIF(total_duration_hours, 0)
            AS observed_ratio_kw

    FROM analytics.vw_charged_site_performance
    WHERE total_duration_hours > 0
)
SELECT
    COUNT(*) AS eligible_site_count,

    CORR(
        avg_power_metadata,
        observed_ratio_kw
    ) AS pearson_correlation,

    AVG(
        ABS(avg_power_metadata - observed_ratio_kw)
    ) AS mean_absolute_difference_kw,

    COUNT(*) FILTER (
        WHERE ABS(
            avg_power_metadata - observed_ratio_kw
        ) <= 1
    ) AS sites_within_1kw_tolerance,

    ROUND(
        (
            COUNT(*) FILTER (
                WHERE ABS(
                    avg_power_metadata - observed_ratio_kw
                ) <= 1
            )::numeric
            / NULLIF(COUNT(*), 0)
        ) * 100,
        2
    ) AS percentage_within_1kw_tolerance

FROM power_comparison;


-- 6. IDENTIFY LARGEST METADATA VOLUME DISCREPANCIES
-- ------------------------------------------------------------
-- Rank sites by absolute difference between metadata
-- volume and observed hourly energy.

SELECT
    site_id,
    total_volume_metadata,
    total_energy_kwh,

    total_volume_metadata - total_energy_kwh
        AS volume_difference_kwh,

    ABS(
        total_volume_metadata - total_energy_kwh
    ) AS absolute_difference_kwh,

    total_volume_metadata
        / NULLIF(total_energy_kwh, 0)
        AS volume_ratio

FROM analytics.vw_charged_site_performance
ORDER BY
    ABS(total_volume_metadata - total_energy_kwh) DESC
LIMIT 20;


-- 7. IDENTIFY LARGEST AVG_POWER DISCREPANCIES
-- ------------------------------------------------------------
-- Rank sites by the absolute difference between metadata
-- average power and the observed aggregate ratio.

SELECT
    site_id,
    avg_power_metadata,

    total_energy_kwh
        / NULLIF(total_duration_hours, 0)
        AS observed_ratio_kw,

    ABS(
        avg_power_metadata
        - (
            total_energy_kwh
            / NULLIF(total_duration_hours, 0)
        )
    ) AS absolute_power_difference_kw

FROM analytics.vw_charged_site_performance
WHERE
    total_duration_hours > 0
    AND avg_power_metadata IS NOT NULL
ORDER BY absolute_power_difference_kw DESC
LIMIT 20;
