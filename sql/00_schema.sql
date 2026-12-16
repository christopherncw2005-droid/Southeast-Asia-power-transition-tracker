-- 00_schema.sql
-- Three layers:
--   raw       the Ember CSVs exactly as downloaded (all areas, all sources)
--   core      cleaned, typed tables for ASEAN members and a few benchmarks
--   analysis  views that answer the project's questions (and feed Excel / Power BI)

DROP SCHEMA IF EXISTS analysis CASCADE;
DROP SCHEMA IF EXISTS core CASCADE;
DROP SCHEMA IF EXISTS raw CASCADE;

CREATE SCHEMA raw;
CREATE SCHEMA core;
CREATE SCHEMA analysis;

-- Column order matches release_generation_yearly_global.csv (Ember, July 2026 format)
CREATE TABLE raw.ember_yearly (
    area                         TEXT,
    iso3                         TEXT,
    year                         INTEGER,
    area_type                    TEXT,
    electricity_source           TEXT,
    is_aggregated_source         BOOLEAN,
    generation_twh               NUMERIC,
    generation_yoy_twh           NUMERIC,
    generation_yoy_pct           NUMERIC,
    share_of_generation_pct      NUMERIC,
    share_of_generation_yoy_pp   NUMERIC,
    capacity_gw                  NUMERIC,
    emissions_mtco2e             NUMERIC,
    emissions_yoy_mtco2e         NUMERIC,
    emissions_yoy_pct            NUMERIC,
    share_of_emissions_pct       NUMERIC,
    emissions_intensity_g_kwh    NUMERIC,
    continent                    TEXT,
    ember_region                 TEXT,
    eu_member                    BOOLEAN,
    oecd_member                  BOOLEAN,
    g20_member                   BOOLEAN,
    g7_member                    BOOLEAN,
    asean_member                 BOOLEAN
);

-- Column order matches release_generation_monthly_global.csv (no capacity column)
CREATE TABLE raw.ember_monthly (
    area                         TEXT,
    iso3                         TEXT,
    month                        DATE,
    area_type                    TEXT,
    electricity_source           TEXT,
    is_aggregated_source         BOOLEAN,
    generation_twh               NUMERIC,
    generation_yoy_twh           NUMERIC,
    generation_yoy_pct           NUMERIC,
    share_of_generation_pct      NUMERIC,
    share_of_generation_yoy_pp   NUMERIC,
    emissions_mtco2e             NUMERIC,
    emissions_yoy_mtco2e         NUMERIC,
    emissions_yoy_pct            NUMERIC,
    share_of_emissions_pct       NUMERIC,
    emissions_intensity_g_kwh    NUMERIC,
    continent                    TEXT,
    ember_region                 TEXT,
    eu_member                    BOOLEAN,
    oecd_member                  BOOLEAN,
    g20_member                   BOOLEAN,
    g7_member                    BOOLEAN,
    asean_member                 BOOLEAN
);
