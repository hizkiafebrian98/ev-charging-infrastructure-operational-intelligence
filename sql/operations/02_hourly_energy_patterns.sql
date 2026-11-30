SELECT
    EXTRACT(
        HOUR FROM timestamp AT TIME ZONE 'America/Los_Angeles'
    )::INTEGER AS hour_of_day,

    COUNT(*) AS observation_count,

    ROUND(
        AVG(volume_kwh)::NUMERIC,
        2
    ) AS avg_energy_kwh,

    ROUND(
        SUM(volume_kwh)::NUMERIC,
        2
    ) AS total_energy_kwh

FROM charged.hourly_operations

GROUP BY hour_of_day
ORDER BY hour_of_day;
