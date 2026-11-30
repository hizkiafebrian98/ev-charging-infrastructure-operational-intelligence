
SELECT
    groups_with_access_code AS access_category,
    COUNT(*) AS station_count,

    ROUND(
        100.0 * COUNT(*)
        / SUM(COUNT(*)) OVER (),
        2
    ) AS inventory_share_pct

FROM afdc.station_snapshots
WHERE snapshot_year = 2026
GROUP BY groups_with_access_code
ORDER BY station_count DESC;



WITH access_classification AS (
    SELECT
        station_id,
        groups_with_access_code AS source_access_category,

        CASE
            WHEN groups_with_access_code LIKE 'TEMPORARILY UNAVAILABLE%'
                THEN 'Temporarily unavailable'
            WHEN groups_with_access_code LIKE 'PLANNED%'
                THEN 'Planned'
            ELSE 'Existing'
        END AS operational_status,

        CASE
            WHEN groups_with_access_code LIKE '%Public%'
                THEN 'Public'
            WHEN groups_with_access_code LIKE '%Private%'
                THEN 'Private'
            ELSE 'Unclassified'
        END AS access_classification

    FROM afdc.station_snapshots
    WHERE snapshot_year = 2026
)

SELECT
    access_classification,
    operational_status,
    COUNT(*) AS station_count

FROM access_classification
GROUP BY
    access_classification,
    operational_status
ORDER BY
    access_classification,
    operational_status;



SELECT
    COUNT(*) AS total_station_records,

    COUNT(*) FILTER (
        WHERE ev_level1_evse_num > 0
    ) AS level1_station_records,

    COUNT(*) FILTER (
        WHERE ev_level2_evse_num > 0
    ) AS level2_station_records,

    COUNT(*) FILTER (
        WHERE ev_dc_fast_count > 0
    ) AS dc_fast_station_records,

    SUM(ev_level1_evse_num) AS level1_evse_total,

    SUM(ev_level2_evse_num) AS level2_evse_total,

    SUM(ev_dc_fast_count) AS dc_fast_evse_total

FROM afdc.station_snapshots
WHERE snapshot_year = 2026;
