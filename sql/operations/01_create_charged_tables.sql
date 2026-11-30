-- CHARGED relational database design
-- Database: ev_charging_intelligence
-- Schema: charged

-- 1. Virtual charging sites
CREATE TABLE charged.sites (
    site_id BIGINT PRIMARY KEY,
    longitude DOUBLE PRECISION NOT NULL,
    latitude DOUBLE PRECISION NOT NULL,
    charger_num INTEGER NOT NULL,
    total_duration DOUBLE PRECISION NOT NULL,
    total_volume DOUBLE PRECISION NOT NULL,
    avg_power DOUBLE PRECISION NOT NULL,
    perimeter DOUBLE PRECISION NOT NULL,
    area DOUBLE PRECISION NOT NULL
);

COMMENT ON TABLE charged.sites IS
    'Metadata for 229 DBSCAN-generated virtual charging sites.';

COMMENT ON COLUMN charged.sites.area IS
    'Source area measurement; unit and interpretation have not been verified.';

COMMENT ON COLUMN charged.sites.total_volume IS
    'Source metadata total volume; not interchangeable with hourly observed energy.';


-- 2. Individual chargers
CREATE TABLE charged.chargers (
    charger_id BIGINT PRIMARY KEY,
    longitude DOUBLE PRECISION NOT NULL,
    latitude DOUBLE PRECISION NOT NULL,
    site_id BIGINT NOT NULL,
    total_duration DOUBLE PRECISION NOT NULL,
    total_volume DOUBLE PRECISION NOT NULL,
    avg_power DOUBLE PRECISION NOT NULL,

    CONSTRAINT fk_chargers_site
        FOREIGN KEY (site_id)
        REFERENCES charged.sites (site_id)
);


-- 3. Hourly weather observations
CREATE TABLE charged.weather_hourly (
    timestamp TIMESTAMPTZ PRIMARY KEY,
    temp DOUBLE PRECISION NOT NULL,
    feelslike DOUBLE PRECISION NOT NULL,
    humidity DOUBLE PRECISION NOT NULL,
    dew DOUBLE PRECISION NOT NULL,
    precip DOUBLE PRECISION NOT NULL,
    snow INTEGER NOT NULL,
    snowdepth INTEGER NOT NULL,
    preciptype TEXT,
    windgust DOUBLE PRECISION NOT NULL,
    windspeed DOUBLE PRECISION NOT NULL,
    winddir DOUBLE PRECISION NOT NULL,
    pressure DOUBLE PRECISION NOT NULL,
    visibility DOUBLE PRECISION NOT NULL,
    cloudcover DOUBLE PRECISION NOT NULL,
    solarradiation DOUBLE PRECISION NOT NULL,
    solarenergy DOUBLE PRECISION NOT NULL,
    uvindex INTEGER NOT NULL,
    conditions INTEGER NOT NULL
);

COMMENT ON TABLE charged.weather_hourly IS
    'Hourly weather observations for the Los Angeles study period.';

COMMENT ON COLUMN charged.weather_hourly.preciptype IS
    'Source precipitation type; NULL means unknown or unreported, not necessarily no precipitation.';


-- 4. Hourly site-level operational fact table
CREATE TABLE charged.hourly_operations (
    timestamp TIMESTAMPTZ NOT NULL,
    site_id BIGINT NOT NULL,
    volume_kwh DOUBLE PRECISION NOT NULL,
    duration_hours DOUBLE PRECISION NOT NULL,
    e_price_usd_per_kwh DOUBLE PRECISION NOT NULL,
    s_price_usd_per_kwh DOUBLE PRECISION NOT NULL,

    CONSTRAINT pk_hourly_operations
        PRIMARY KEY (timestamp, site_id),

    CONSTRAINT fk_hourly_operations_site
        FOREIGN KEY (site_id)
        REFERENCES charged.sites (site_id),

    CONSTRAINT fk_hourly_operations_weather
        FOREIGN KEY (timestamp)
        REFERENCES charged.weather_hourly (timestamp)
);

COMMENT ON TABLE charged.hourly_operations IS
    'One operational observation per virtual site per hour.';

COMMENT ON COLUMN charged.hourly_operations.volume_kwh IS
    'Energy volume in kWh; this is not a charging session count.';

COMMENT ON COLUMN charged.hourly_operations.duration_hours IS
    'Accumulated duration in hours; this is not charger occupancy.';


-- 5. Points of interest
CREATE TABLE charged.poi (
    poi_id BIGINT PRIMARY KEY,
    type TEXT NOT NULL,
    longitude DOUBLE PRECISION NOT NULL,
    latitude DOUBLE PRECISION NOT NULL
);

COMMENT ON TABLE charged.poi IS
    'Points of interest from the CHARGED dataset; no direct site relationship is assumed.';


-- 6. Site-to-site distance matrix in relational form
CREATE TABLE charged.site_distances (
    site_id BIGINT NOT NULL,
    neighbor_site_id BIGINT NOT NULL,
    distance_km DOUBLE PRECISION NOT NULL,

    CONSTRAINT pk_site_distances
        PRIMARY KEY (site_id, neighbor_site_id),

    CONSTRAINT fk_site_distances_site
        FOREIGN KEY (site_id)
        REFERENCES charged.sites (site_id),

    CONSTRAINT fk_site_distances_neighbor
        FOREIGN KEY (neighbor_site_id)
        REFERENCES charged.sites (site_id)
);

COMMENT ON TABLE charged.site_distances IS
    'Complete directed representation of the source 229 by 229 geodesic distance matrix.';


-- 7. Dataset-level metadata
CREATE TABLE charged.dataset_info (
    info_id SMALLINT PRIMARY KEY DEFAULT 1,
    city TEXT NOT NULL,
    country TEXT NOT NULL,
    abbreviation TEXT NOT NULL,
    total_chargers INTEGER NOT NULL,
    total_sites INTEGER NOT NULL,
    dbscan_eps DOUBLE PRECISION NOT NULL,
    total_duration DOUBLE PRECISION NOT NULL,
    total_volume DOUBLE PRECISION NOT NULL,
    avg_power DOUBLE PRECISION NOT NULL,

    CONSTRAINT chk_dataset_info_singleton
        CHECK (info_id = 1)
);

COMMENT ON TABLE charged.dataset_info IS
    'Single-row metadata describing the source CHARGED dataset.';
