-- AFDC relational table
-- Database: ev_charging_intelligence
-- Schema: afdc
-- Table: station_snapshots
-- Grain: One station record per annual snapshot

CREATE TABLE afdc.station_snapshots (

    -- Station identification
    station_id BIGINT NOT NULL,
    snapshot_year SMALLINT NOT NULL,

    -- Basic station information
    fuel_type_code TEXT NOT NULL,
    station_name TEXT,
    street_address TEXT,
    intersection_directions TEXT,
    city TEXT,
    state TEXT,
    zip_source TEXT,
    station_phone TEXT,
    status_code TEXT NOT NULL,

    -- Access information
    expected_date_raw TEXT,
    groups_with_access_code TEXT NOT NULL,
    access_days_time TEXT,
    cards_accepted TEXT,
    access_days_time_french TEXT,
    groups_with_access_code_french TEXT NOT NULL,
    access_code TEXT,
    access_detail_code TEXT,
    restricted_access BOOLEAN,

    -- EV equipment and network
    ev_level1_evse_num INTEGER,
    ev_level2_evse_num INTEGER,
    ev_dc_fast_count INTEGER,
    ev_other_info TEXT,
    ev_network TEXT,
    ev_network_web TEXT,
    ev_connector_types TEXT,
    ev_on_site_renewable_source TEXT,
    ev_workplace_charging BOOLEAN,
    ev_pricing TEXT,

    -- Geographic information
    geocode_status TEXT,
    latitude DOUBLE PRECISION NOT NULL,
    longitude DOUBLE PRECISION NOT NULL,
    country TEXT NOT NULL,
    state_code TEXT,

    -- Original source date fields
    date_last_confirmed_raw TEXT,
    updated_at_raw TEXT NOT NULL,
    open_date_raw TEXT,

    -- Ownership and facility information
    owner_type_code TEXT,
    federal_agency_id BIGINT,
    federal_agency_name TEXT,
    federal_agency_code TEXT,
    facility_type TEXT,
    nps_unit_name TEXT,
    maximum_vehicle_class TEXT,
    funding_sources TEXT,

    -- ZIP standardization
    zip_raw_text TEXT,
    zip_code TEXT,
    zip_quality_flag TEXT NOT NULL,

    -- Standardized date fields
    open_date DATE,
    expected_date DATE,
    date_last_confirmed DATE,
    updated_at TIMESTAMPTZ NOT NULL,
    open_date_quality_flag TEXT NOT NULL,

    -- Geographic quality fields
    state_quality_flag TEXT NOT NULL,
    coordinate_quality_flag TEXT NOT NULL,
    coordinate_duplicate_flag BOOLEAN NOT NULL,

    -- Composite primary key
    CONSTRAINT pk_station_snapshots
        PRIMARY KEY (snapshot_year, station_id)

);

COMMENT ON TABLE afdc.station_snapshots IS
    'Historical AFDC station inventory records, one row per station per annual snapshot.';

COMMENT ON COLUMN afdc.station_snapshots.station_id IS
    'Original AFDC station identifier.';

COMMENT ON COLUMN afdc.station_snapshots.snapshot_year IS
    'Year of the historical AFDC snapshot.';

COMMENT ON COLUMN afdc.station_snapshots.coordinate_duplicate_flag IS
    'Indicates whether the station coordinates are duplicated within the cleaned dataset.';
