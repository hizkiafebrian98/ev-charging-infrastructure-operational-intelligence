-- Nearest-neighbor distance for each site

WITH nearest_neighbors AS (
    SELECT
        site_id,
        MIN(distance_km) AS nearest_neighbor_distance_km
    FROM charged.site_distances
    WHERE site_id <> neighbor_site_id
    GROUP BY site_id
)

SELECT
    COUNT(*) AS total_sites,
    ROUND(AVG(nearest_neighbor_distance_km)::NUMERIC, 4)
        AS mean_nearest_distance_km,
    ROUND(
        PERCENTILE_CONT(0.5)
        WITHIN GROUP (ORDER BY nearest_neighbor_distance_km)::NUMERIC,
        4
    ) AS median_nearest_distance_km,
    ROUND(MIN(nearest_neighbor_distance_km)::NUMERIC, 4)
        AS minimum_nearest_distance_km,
    ROUND(MAX(nearest_neighbor_distance_km)::NUMERIC, 4)
        AS maximum_nearest_distance_km,
    ROUND(STDDEV(nearest_neighbor_distance_km)::NUMERIC, 4)
        AS std_nearest_distance_km
FROM nearest_neighbors;
