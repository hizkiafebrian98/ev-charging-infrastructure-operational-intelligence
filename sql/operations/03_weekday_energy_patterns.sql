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
        EXTRACT(DOW FROM local_timestamp)::INTEGER
            AS weekday_number,
        SUM(volume_kwh) AS daily_energy_kwh
    FROM local_operations
    GROUP BY
        local_timestamp::DATE,
        EXTRACT(DOW FROM local_timestamp)
)

SELECT
    weekday_number,

    TO_CHAR(
        DATE '2023-01-01' + weekday_number,
        'FMDay'
    ) AS weekday_name,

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

GROUP BY weekday_number
ORDER BY weekday_number;
