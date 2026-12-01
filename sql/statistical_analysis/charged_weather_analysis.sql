
-- ============================================================
-- CHARGED WEATHER ANALYSIS
-- 1. Regression dataset extraction
--
-- Grain: One row per hourly timestamp
-- Expected rows: 4,392
-- Timezone: America/Los_Angeles
-- ============================================================

SELECT
    observation_timestamp,
    local_timestamp,
    local_date,
    local_hour,
    local_weekday,
    weekday_name,
    year_month,

    -- Weather predictors
    temp,
    humidity,
    precip,
    windspeed,
    cloudcover,
    solarradiation,
    pressure,
    visibility,

    -- Operational target
    total_energy_kwh

FROM analytics.vw_charged_weather_impact

ORDER BY observation_timestamp;



-- ============================================================
-- 2. Weather variable descriptive statistics
-- ============================================================

SELECT
    COUNT(*) AS observation_count,

    ROUND(AVG(temp)::numeric, 3) AS mean_temp,
    ROUND(STDDEV_POP(temp)::numeric, 3) AS std_temp,

    ROUND(AVG(humidity)::numeric, 3) AS mean_humidity,
    ROUND(STDDEV_POP(humidity)::numeric, 3) AS std_humidity,

    ROUND(AVG(precip)::numeric, 3) AS mean_precip,
    ROUND(STDDEV_POP(precip)::numeric, 3) AS std_precip,

    ROUND(AVG(windspeed)::numeric, 3) AS mean_windspeed,
    ROUND(STDDEV_POP(windspeed)::numeric, 3) AS std_windspeed,

    ROUND(AVG(cloudcover)::numeric, 3) AS mean_cloudcover,
    ROUND(STDDEV_POP(cloudcover)::numeric, 3) AS std_cloudcover,

    ROUND(AVG(solarradiation)::numeric, 3) AS mean_solarradiation,
    ROUND(STDDEV_POP(solarradiation)::numeric, 3)
        AS std_solarradiation,

    ROUND(AVG(pressure)::numeric, 3) AS mean_pressure,
    ROUND(STDDEV_POP(pressure)::numeric, 3) AS std_pressure,

    ROUND(AVG(visibility)::numeric, 3) AS mean_visibility,
    ROUND(STDDEV_POP(visibility)::numeric, 3)
        AS std_visibility

FROM analytics.vw_charged_weather_impact;



-- ============================================================
-- 3. Precipitation group comparison
-- ============================================================

SELECT
    CASE
        WHEN precip > 0 THEN 'Positive precipitation'
        WHEN precip = 0 THEN 'Zero precipitation'
        ELSE 'Missing precipitation'
    END AS precipitation_group,

    COUNT(*) AS observation_count,

    ROUND(AVG(total_energy_kwh)::numeric, 2)
        AS mean_energy_kwh,

    ROUND(
        PERCENTILE_CONT(0.50)
        WITHIN GROUP (ORDER BY total_energy_kwh)::numeric,
        2
    ) AS median_energy_kwh,

    ROUND(STDDEV_POP(total_energy_kwh)::numeric, 2)
        AS std_energy_kwh

FROM analytics.vw_charged_weather_impact

GROUP BY
    CASE
        WHEN precip > 0 THEN 'Positive precipitation'
        WHEN precip = 0 THEN 'Zero precipitation'
        ELSE 'Missing precipitation'
    END

ORDER BY precipitation_group;



-- ============================================================
-- 4. Weather condition code comparison
-- ============================================================

SELECT
    conditions AS condition_code,
    COUNT(*) AS observation_count,

    ROUND(AVG(total_energy_kwh)::numeric, 2)
        AS mean_energy_kwh,

    ROUND(
        PERCENTILE_CONT(0.50)
        WITHIN GROUP (ORDER BY total_energy_kwh)::numeric,
        2
    ) AS median_energy_kwh,

    ROUND(STDDEV_POP(total_energy_kwh)::numeric, 2)
        AS std_energy_kwh

FROM analytics.vw_charged_weather_impact

GROUP BY conditions
ORDER BY conditions;
