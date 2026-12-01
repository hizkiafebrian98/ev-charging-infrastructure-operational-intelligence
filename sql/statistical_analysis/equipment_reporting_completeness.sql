
-- Equipment reporting completeness
-- Snapshot: 2026
-- Original SQL text: not recovered; reconstructed from documented findings.

WITH snapshot AS (
    SELECT
        station_id,
        ev_level1_evse_num,
        ev_level2_evse_num,
        ev_dc_fast_count
    FROM analytics.vw_afdc_station_details
    WHERE snapshot_year = 2026
),

equipment_values AS (
    SELECT
        s.station_id,
        e.equipment_type,
        e.port_count
    FROM snapshot s
    CROSS JOIN LATERAL (
        VALUES
            ('Level 1', s.ev_level1_evse_num),
            ('Level 2', s.ev_level2_evse_num),
            ('DC Fast', s.ev_dc_fast_count)
    ) AS e(equipment_type, port_count)
)

SELECT
    equipment_type,
    COUNT(*) AS station_records,
    COUNT(port_count) AS records_with_reported_count,
    COUNT(*) FILTER (
        WHERE port_count > 0
    ) AS records_with_positive_count,
    COUNT(*) FILTER (
        WHERE port_count IS NULL
    ) AS records_with_missing_count,
    COUNT(*) FILTER (
        WHERE port_count = 0
    ) AS records_with_zero_count,
    COUNT(*) FILTER (
        WHERE port_count < 0
    ) AS records_with_negative_count,
    SUM(port_count) AS total_reported_ports,
    ROUND(
        100.0 * COUNT(port_count) / NULLIF(COUNT(*), 0),
        2
    ) AS reporting_coverage_pct,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE port_count > 0)
        / NULLIF(COUNT(*), 0),
        2
    ) AS positive_reporting_pct
FROM equipment_values
GROUP BY equipment_type
ORDER BY
    CASE equipment_type
        WHEN 'Level 1' THEN 1
        WHEN 'Level 2' THEN 2
        WHEN 'DC Fast' THEN 3
    END;
