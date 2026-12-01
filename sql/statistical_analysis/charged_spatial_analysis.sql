
-- ============================================================
-- CHARGED SPATIAL ANALYSIS
-- 1. Spatial analysis dataset
--
-- Grain: One row per site
-- Expected rows: 229
-- ============================================================

SELECT
    site_id,
    latitude,
    longitude,

    -- Infrastructure
    charger_count,

    -- Operational performance
    observation_count,
    total_energy_kwh,
    total_duration_hours,

    -- Derived operational metrics
    energy_per_charger_kwh,
    energy_rank,
    network_energy_share_pct

FROM analytics.vw_charged_spatial_intelligence

ORDER BY site_id;



-- ============================================================
-- 2. Nearest-neighbor distance by site
-- ============================================================

SELECT
    site_id,
    nearest_neighbor_site_id,
    nearest_neighbor_distance_km,
    neighbor_count,
    avg_neighbor_distance_km,
    min_neighbor_distance_km,
    max_neighbor_distance_km,
    stddev_neighbor_distance_km,

    neighbors_within_1km,
    neighbors_within_2km,
    neighbors_within_5km

FROM analytics.vw_charged_spatial_intelligence

ORDER BY nearest_neighbor_distance_km DESC;



-- ============================================================
-- 3. Pairwise site distance matrix
--
-- Grain: One row per origin site and neighboring site
-- Source: charged.site_distances
-- ============================================================

SELECT
    site_id,
    neighbor_site_id,
    distance_km

FROM charged.site_distances

WHERE site_id <> neighbor_site_id

ORDER BY
    site_id,
    distance_km,
    neighbor_site_id;



-- ============================================================
-- 4. Nearest-neighbor reconstruction
-- ============================================================

WITH ranked_neighbors AS (
    SELECT
        site_id,
        neighbor_site_id,
        distance_km,

        ROW_NUMBER() OVER (
            PARTITION BY site_id
            ORDER BY
                distance_km ASC,
                neighbor_site_id ASC
        ) AS neighbor_rank

    FROM charged.site_distances

    WHERE site_id <> neighbor_site_id
)

SELECT
    site_id,
    neighbor_site_id AS nearest_neighbor_site_id,
    distance_km AS nearest_neighbor_distance_km

FROM ranked_neighbors

WHERE neighbor_rank = 1

ORDER BY nearest_neighbor_distance_km DESC;



-- ============================================================
-- 5. Nearest-neighbor distance distribution
-- ============================================================

WITH ranked_neighbors AS (
    SELECT
        site_id,
        distance_km,

        ROW_NUMBER() OVER (
            PARTITION BY site_id
            ORDER BY
                distance_km ASC,
                neighbor_site_id ASC
        ) AS neighbor_rank

    FROM charged.site_distances

    WHERE site_id <> neighbor_site_id
),

nearest_distances AS (
    SELECT
        site_id,
        distance_km
    FROM ranked_neighbors
    WHERE neighbor_rank = 1
)

SELECT
    COUNT(*) AS site_count,

    ROUND(AVG(distance_km)::numeric, 6)
        AS mean_distance_km,

    ROUND(STDDEV_POP(distance_km)::numeric, 6)
        AS std_distance_km,

    ROUND(MIN(distance_km)::numeric, 6)
        AS min_distance_km,

    ROUND(
        PERCENTILE_CONT(0.25)
        WITHIN GROUP (ORDER BY distance_km)::numeric,
        6
    ) AS q1_distance_km,

    ROUND(
        PERCENTILE_CONT(0.50)
        WITHIN GROUP (ORDER BY distance_km)::numeric,
        6
    ) AS median_distance_km,

    ROUND(
        PERCENTILE_CONT(0.75)
        WITHIN GROUP (ORDER BY distance_km)::numeric,
        6
    ) AS q3_distance_km,

    ROUND(MAX(distance_km)::numeric, 6)
        AS max_distance_km

FROM nearest_distances;
