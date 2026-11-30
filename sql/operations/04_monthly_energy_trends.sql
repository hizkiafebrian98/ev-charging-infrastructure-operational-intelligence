WITH local_operations AS (
    SELECT
        timestamp AT TIME ZONE 'America/Los_Angeles'
            AS local_timestamp,
        volume_kwh
    FROM charged.hourly_operations
),

daily_energy AS (
    SELECT
        local_timestamp::DATE AS operation_date,
        DATE_TRUNC('month', local_timestamp)::DATE AS month_start,
        SUM(volume_kwh) AS daily_energy_kwh
    FROM local_operations
    GROUP BY
        local_timestamp::DATE,
        DATE_TRUNC('month', local_timestamp)::DATE
)

SELECT
    month_start,

    TO_CHAR(month_start, 'FMMonth YYYY') AS month_name,

    COUNT(*) AS observed_days,

    ROUND(
        AVG(daily_energy_kwh)::NUMERIC,
        2
    ) AS avg_daily_energy_kwh,

    ROUND(
        SUM(daily_energy_kwh)::NUMERIC,
        2
    ) AS total_energy_kwh

FROM daily_energy

GROUP BY month_start
ORDER BY month_start;
