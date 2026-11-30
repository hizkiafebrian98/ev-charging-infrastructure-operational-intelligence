-- ============================================================
-- CHARGED ANALYTICAL VIEWS
-- 01. Site Performance
--
-- Grain: One row per site_id
-- Source: charged.sites
--         charged.chargers
--         charged.hourly_operations
-- ============================================================

CREATE OR REPLACE VIEW analytics.vw_charged_site_performance AS

WITH charger_counts AS (
    SELECT
        site_id,
        COUNT(*) AS charger_count
    FROM charged.chargers
    GROUP BY site_id
),

site_operations AS (
    SELECT
        site_id,

        COUNT(*) AS observation_count,

        SUM(volume_kwh) AS total_energy_kwh,
        SUM(duration_hours) AS total_duration_hours,

        AVG(volume_kwh) AS avg_energy_per_observation_kwh,
        AVG(duration_hours) AS avg_duration_per_observation_hours,

        AVG(e_price_usd_per_kwh) AS avg_e_price_usd_per_kwh,
        AVG(s_price_usd_per_kwh) AS avg_s_price_usd_per_kwh

    FROM charged.hourly_operations
    GROUP BY site_id
),

site_metrics AS (
    SELECT
        s.site_id,
        s.latitude,
        s.longitude,

        -- Charger information
        COALESCE(cc.charger_count, 0) AS charger_count,
        s.charger_num AS charger_num_metadata,

        -- Operational observations
        so.observation_count,
        so.total_energy_kwh,
        so.total_duration_hours,

        so.avg_energy_per_observation_kwh,
        so.avg_duration_per_observation_hours,

        -- Pricing
        so.avg_e_price_usd_per_kwh,
        so.avg_s_price_usd_per_kwh,

        -- Source metadata, kept separate from observations
        s.total_volume AS total_volume_metadata,
        s.total_duration AS total_duration_metadata,
        s.avg_power AS avg_power_metadata,
        s.perimeter,
        s.area,

        -- Energy per registered charger
        so.total_energy_kwh
            / NULLIF(cc.charger_count, 0)
            AS energy_per_charger_kwh

    FROM charged.sites s

    LEFT JOIN charger_counts cc
        ON s.site_id = cc.site_id

    LEFT JOIN site_operations so
        ON s.site_id = so.site_id
),

ranked_sites AS (
    SELECT
        *,

        RANK() OVER (
            ORDER BY total_energy_kwh DESC NULLS LAST
        ) AS energy_rank,

        SUM(total_energy_kwh) OVER ()
            AS network_energy_total_kwh

    FROM site_metrics
)

SELECT
    *,

    100.0 * total_energy_kwh
        / NULLIF(network_energy_total_kwh, 0)
        AS network_energy_share_pct

FROM ranked_sites;



-- ============================================================
-- 02. Temporal Patterns
--
-- Grain:
--   hourly  = one row per hour of day
--   weekly  = one row per weekday
--   monthly = one row per month
--
-- Timezone: America/Los_Angeles
-- ============================================================

CREATE OR REPLACE VIEW analytics.vw_charged_temporal_patterns AS

WITH localized_operations AS (
    SELECT
        site_id,
        volume_kwh,
        duration_hours,
        timestamp AT TIME ZONE 'America/Los_Angeles' AS local_timestamp
    FROM charged.hourly_operations
),

-- 1. Hourly patterns
hourly_patterns AS (
    SELECT
        'hourly'::text AS temporal_grain,
        EXTRACT(HOUR FROM local_timestamp)::integer AS period_key,
        MIN(TO_CHAR(local_timestamp, 'HH24:00')) AS period_label,
        COUNT(*) AS observation_count,
        COUNT(DISTINCT site_id) AS active_site_count,
        COUNT(DISTINCT local_timestamp::date) AS active_day_count,
        SUM(volume_kwh) AS total_energy_kwh,
        SUM(duration_hours) AS total_duration_hours,
        AVG(volume_kwh) AS avg_energy_per_observation_kwh,
        AVG(duration_hours) AS avg_duration_per_observation_hours,
        SUM(volume_kwh) /
            NULLIF(COUNT(DISTINCT local_timestamp::date), 0)
            AS avg_daily_network_energy_kwh
    FROM localized_operations
    GROUP BY EXTRACT(HOUR FROM local_timestamp)
),

-- 2. Weekly patterns
weekly_patterns AS (
    SELECT
        'weekly'::text AS temporal_grain,
        EXTRACT(ISODOW FROM local_timestamp)::integer AS period_key,
        MIN(TO_CHAR(local_timestamp, 'FMDay')) AS period_label,
        COUNT(*) AS observation_count,
        COUNT(DISTINCT site_id) AS active_site_count,
        COUNT(DISTINCT local_timestamp::date) AS active_day_count,
        SUM(volume_kwh) AS total_energy_kwh,
        SUM(duration_hours) AS total_duration_hours,
        AVG(volume_kwh) AS avg_energy_per_observation_kwh,
        AVG(duration_hours) AS avg_duration_per_observation_hours,
        SUM(volume_kwh) /
            NULLIF(COUNT(DISTINCT local_timestamp::date), 0)
            AS avg_daily_network_energy_kwh
    FROM localized_operations
    GROUP BY EXTRACT(ISODOW FROM local_timestamp)
),

-- 3. Monthly patterns
monthly_patterns AS (
    SELECT
        'monthly'::text AS temporal_grain,
        EXTRACT(MONTH FROM local_timestamp)::integer AS period_key,
        MIN(TO_CHAR(local_timestamp, 'YYYY-MM')) AS period_label,
        COUNT(*) AS observation_count,
        COUNT(DISTINCT site_id) AS active_site_count,
        COUNT(DISTINCT local_timestamp::date) AS active_day_count,
        SUM(volume_kwh) AS total_energy_kwh,
        SUM(duration_hours) AS total_duration_hours,
        AVG(volume_kwh) AS avg_energy_per_observation_kwh,
        AVG(duration_hours) AS avg_duration_per_observation_hours,
        SUM(volume_kwh) /
            NULLIF(COUNT(DISTINCT local_timestamp::date), 0)
            AS avg_daily_network_energy_kwh
    FROM localized_operations
    GROUP BY
        EXTRACT(YEAR FROM local_timestamp),
        EXTRACT(MONTH FROM local_timestamp)
)

SELECT * FROM hourly_patterns
UNION ALL
SELECT * FROM weekly_patterns
UNION ALL
SELECT * FROM monthly_patterns;


--Create the weather impact view

CREATE OR REPLACE VIEW analytics.vw_charged_weather_impact AS

WITH localized_weather AS (
    SELECT
        timestamp AS observation_timestamp,
        timestamp AT TIME ZONE 'America/Los_Angeles'
            AS local_timestamp,

        temp,
        feelslike,
        humidity,
        dew,
        precip,
        snow,
        snowdepth,
        preciptype,
        windgust,
        windspeed,
        winddir,
        pressure,
        visibility,
        cloudcover,
        solarradiation,
        solarenergy,
        uvindex,
        conditions

    FROM charged.weather_hourly
),

network_operations AS (
    SELECT
        timestamp AS observation_timestamp,

        COUNT(*) AS observation_count,
        COUNT(DISTINCT site_id) AS reporting_site_count,

        SUM(volume_kwh) AS total_energy_kwh,
        SUM(duration_hours) AS total_duration_hours,

        AVG(volume_kwh) AS avg_energy_per_site_kwh,
        AVG(duration_hours) AS avg_duration_per_site_hours,

        AVG(e_price_usd_per_kwh) AS avg_e_price_usd_per_kwh,
        AVG(s_price_usd_per_kwh) AS avg_s_price_usd_per_kwh

    FROM charged.hourly_operations
    GROUP BY timestamp
)

SELECT
    w.observation_timestamp,
    w.local_timestamp,

    w.local_timestamp::date AS local_date,
    EXTRACT(HOUR FROM w.local_timestamp)::integer AS local_hour,
    EXTRACT(ISODOW FROM w.local_timestamp)::integer AS local_weekday,
    TO_CHAR(w.local_timestamp, 'FMDay') AS weekday_name,
    TO_CHAR(w.local_timestamp, 'YYYY-MM') AS year_month,

    -- Weather measurements
    w.temp,
    w.feelslike,
    w.humidity,
    w.dew,
    w.precip,
    w.snow,
    w.snowdepth,
    w.preciptype,
    w.windgust,
    w.windspeed,
    w.winddir,
    w.pressure,
    w.visibility,
    w.cloudcover,
    w.solarradiation,
    w.solarenergy,
    w.uvindex,
    w.conditions,

    -- Precipitation indicator
    CASE
        WHEN w.precip > 0 THEN TRUE
        WHEN w.precip = 0 THEN FALSE
        ELSE NULL
    END AS has_precipitation,

    -- Network charging operations
    o.observation_count,
    o.reporting_site_count,
    o.total_energy_kwh,
    o.total_duration_hours,
    o.avg_energy_per_site_kwh,
    o.avg_duration_per_site_hours,
    o.avg_e_price_usd_per_kwh,
    o.avg_s_price_usd_per_kwh

FROM localized_weather w
INNER JOIN network_operations o
    ON w.observation_timestamp = o.observation_timestamp;


-- Create analytics.vw_charged_spatial_intelligence

CREATE OR REPLACE VIEW analytics.vw_charged_spatial_intelligence AS

WITH distance_metrics AS (
    SELECT
        site_id,

        COUNT(*) AS neighbor_count,

        AVG(distance_km) AS avg_neighbor_distance_km,

        MIN(distance_km) AS min_neighbor_distance_km,

        MAX(distance_km) AS max_neighbor_distance_km,

        STDDEV_POP(distance_km) AS stddev_neighbor_distance_km,

        COUNT(*) FILTER (
            WHERE distance_km <= 1
        ) AS neighbors_within_1km,

        COUNT(*) FILTER (
            WHERE distance_km <= 2
        ) AS neighbors_within_2km,

        COUNT(*) FILTER (
            WHERE distance_km <= 5
        ) AS neighbors_within_5km

    FROM charged.site_distances

    WHERE site_id <> neighbor_site_id

    GROUP BY site_id
),

ranked_neighbors AS (
    SELECT
        site_id,
        neighbor_site_id,
        distance_km,

        ROW_NUMBER() OVER (
            PARTITION BY site_id
            ORDER BY distance_km ASC, neighbor_site_id ASC
        ) AS neighbor_rank

    FROM charged.site_distances

    WHERE site_id <> neighbor_site_id
),

nearest_neighbors AS (
    SELECT
        site_id,
        neighbor_site_id AS nearest_neighbor_site_id,
        distance_km AS nearest_neighbor_distance_km

    FROM ranked_neighbors

    WHERE neighbor_rank = 1
)

SELECT
    p.*,

    -- Nearest-neighbor information
    nn.nearest_neighbor_site_id,
    nn.nearest_neighbor_distance_km,

    -- Overall spatial proximity
    dm.neighbor_count,
    dm.avg_neighbor_distance_km,
    dm.min_neighbor_distance_km,
    dm.max_neighbor_distance_km,
    dm.stddev_neighbor_distance_km,

    -- Local neighbor density
    dm.neighbors_within_1km,
    dm.neighbors_within_2km,
    dm.neighbors_within_5km

FROM analytics.vw_charged_site_performance p

LEFT JOIN distance_metrics dm
    ON p.site_id = dm.site_id

LEFT JOIN nearest_neighbors nn
    ON p.site_id = nn.site_id;