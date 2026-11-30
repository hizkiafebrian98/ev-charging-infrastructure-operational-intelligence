-- Database schema creation
-- Database: ev_charging_intelligence

CREATE SCHEMA IF NOT EXISTS afdc
    AUTHORIZATION postgres;

CREATE SCHEMA IF NOT EXISTS charged
    AUTHORIZATION postgres;

CREATE SCHEMA IF NOT EXISTS analytics
    AUTHORIZATION postgres;


-- Document schema purposes

COMMENT ON SCHEMA afdc IS
    'US Alternative Fuels Data Center charging infrastructure inventory.';

COMMENT ON SCHEMA charged IS
    'CHARGED Los Angeles EV charging operational and spatial data.';

COMMENT ON SCHEMA analytics IS
    'Curated analytical views and reporting datasets.';
