
-- EV charging equipment profile composition
-- Snapshot: 2026
-- Original SQL text: not recovered; reconstructed from documented findings.

WITH equipment_flags AS (
    SELECT
        station_id,
        (ev_level1_evse_num > 0) AS has_level1,
        (ev_level2_evse_num > 0) AS has_level2,
        (ev_dc_fast_count > 0) AS has_dc_fast
    FROM analytics.vw_afdc_station_details
    WHERE snapshot_year = 2026
),

equipment_profiles AS (
    SELECT
        station_id,
        CASE
            WHEN has_level1 AND has_level2 AND has_dc_fast
                THEN 'Level 1 + Level 2 + DC Fast'
            WHEN has_level1 AND has_level2
                THEN 'Level 1 + Level 2'
            WHEN has_level1 AND has_dc_fast
                THEN 'Level 1 + DC Fast'
            WHEN has_level2 AND has_dc_fast
                THEN 'Level 2 + DC Fast'
            WHEN has_level1
                THEN 'Level 1 only'
            WHEN has_level2
                THEN 'Level 2 only'
            WHEN has_dc_fast
                THEN 'DC Fast only'
            ELSE 'No positive equipment count reported'
        END AS equipment_profile
    FROM equipment_flags
)

SELECT
    equipment_profile,
    COUNT(*) AS station_records,
    ROUND(
        100.0 * COUNT(*) / SUM(COUNT(*)) OVER (),
        2
    ) AS inventory_share_pct
FROM equipment_profiles
GROUP BY equipment_profile
ORDER BY station_records DESC;
