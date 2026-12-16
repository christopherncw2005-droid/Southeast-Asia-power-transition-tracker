-- 02_core_tables.sql
-- Cleaned tables for the 10 ASEAN members plus benchmarks (ASEAN total, Asia, World, China, India).

-- ---------------------------------------------------------------- areas
CREATE TABLE core.dim_area (
    area           TEXT PRIMARY KEY,      -- short display name used everywhere below
    ember_name     TEXT NOT NULL UNIQUE,  -- name as it appears in the Ember files
    iso3           TEXT,
    area_role      TEXT NOT NULL,         -- 'ASEAN member' | 'Benchmark'
    subregion      TEXT,                  -- 'Mainland' | 'Maritime' for members
    sort_order     INTEGER NOT NULL
);

INSERT INTO core.dim_area (area, ember_name, area_role, subregion, sort_order) VALUES
    ('Indonesia',   'Indonesia',         'ASEAN member', 'Maritime',  1),
    ('Vietnam',     'Viet Nam',          'ASEAN member', 'Mainland',  2),
    ('Thailand',    'Thailand',          'ASEAN member', 'Mainland',  3),
    ('Malaysia',    'Malaysia',          'ASEAN member', 'Maritime',  4),
    ('Philippines', 'The Philippines',   'ASEAN member', 'Maritime',  5),
    ('Singapore',   'Singapore',         'ASEAN member', 'Maritime',  6),
    ('Myanmar',     'Myanmar',           'ASEAN member', 'Mainland',  7),
    ('Laos',        'Lao PDR',           'ASEAN member', 'Mainland',  8),
    ('Cambodia',    'Cambodia',          'ASEAN member', 'Mainland',  9),
    ('Brunei',      'Brunei Darussalam', 'ASEAN member', 'Maritime', 10),
    ('ASEAN',       'ASEAN',             'Benchmark',    NULL,       11),
    ('China',       'China',             'Benchmark',    NULL,       12),
    ('India',       'India',             'Benchmark',    NULL,       13),
    ('Asia',        'Asia',              'Benchmark',    NULL,       14),
    ('World',       'World',             'Benchmark',    NULL,       15);

UPDATE core.dim_area d
SET iso3 = r.iso3
FROM (SELECT DISTINCT area, iso3 FROM raw.ember_yearly WHERE iso3 IS NOT NULL) r
WHERE r.area = d.ember_name;

-- ---------------------------------------------------------------- electricity sources
CREATE TABLE core.dim_source (
    source         TEXT PRIMARY KEY,
    is_aggregate   BOOLEAN NOT NULL,
    source_group   TEXT NOT NULL,   -- Clean | Fossil | Trade | Aggregate
    sort_order     INTEGER NOT NULL
);

INSERT INTO core.dim_source VALUES
    ('Coal',                                  FALSE, 'Fossil',     1),
    ('Gas',                                   FALSE, 'Fossil',     2),
    ('Other fossil',                          FALSE, 'Fossil',     3),
    ('Hydro',                                 FALSE, 'Clean',      4),
    ('Bioenergy',                             FALSE, 'Clean',      5),
    ('Other renewables',                      FALSE, 'Clean',      6),
    ('Nuclear',                               FALSE, 'Clean',      7),
    ('Solar',                                 FALSE, 'Clean',      8),
    ('Wind',                                  FALSE, 'Clean',      9),
    ('Net imports',                           FALSE, 'Trade',     10),
    ('Fossil',                                TRUE,  'Aggregate', 11),
    ('Clean',                                 TRUE,  'Aggregate', 12),
    ('Renewables',                            TRUE,  'Aggregate', 13),
    ('Wind and solar',                        TRUE,  'Aggregate', 14),
    ('Hydro, bioenergy and other renewables', TRUE,  'Aggregate', 15),
    ('Total generation',                      TRUE,  'Aggregate', 16),
    ('Demand',                                TRUE,  'Aggregate', 17);

-- ---------------------------------------------------------------- facts
CREATE TABLE core.yearly (
    area               TEXT    NOT NULL REFERENCES core.dim_area(area),
    year               INTEGER NOT NULL,
    source             TEXT    NOT NULL REFERENCES core.dim_source(source),
    generation_twh     NUMERIC,
    share_pct          NUMERIC,
    capacity_gw        NUMERIC,
    emissions_mtco2e   NUMERIC,
    intensity_g_kwh    NUMERIC,
    PRIMARY KEY (area, year, source)
);

INSERT INTO core.yearly
SELECT d.area, r.year, r.electricity_source, r.generation_twh, r.share_of_generation_pct, r.capacity_gw,
       r.emissions_mtco2e, r.emissions_intensity_g_kwh
FROM raw.ember_yearly r
JOIN core.dim_area d ON d.ember_name = r.area
WHERE r.year >= 2000;

CREATE TABLE core.monthly (
    area               TEXT    NOT NULL REFERENCES core.dim_area(area),
    month              DATE    NOT NULL,
    source             TEXT    NOT NULL REFERENCES core.dim_source(source),
    generation_twh     NUMERIC,
    share_pct          NUMERIC,
    emissions_mtco2e   NUMERIC,
    intensity_g_kwh    NUMERIC,
    PRIMARY KEY (area, month, source)
);

INSERT INTO core.monthly
SELECT d.area, r.month, r.electricity_source, r.generation_twh, r.share_of_generation_pct,
       r.emissions_mtco2e, r.emissions_intensity_g_kwh
FROM raw.ember_monthly r
JOIN core.dim_area d ON d.ember_name = r.area;

-- Coverage per area, so later queries can compare like with like
CREATE VIEW core.area_coverage AS
SELECT d.area, d.area_role, d.subregion,
       (SELECT MIN(year) FROM core.yearly y WHERE y.area = d.area) AS first_year,
       (SELECT MAX(year) FROM core.yearly y WHERE y.area = d.area) AS latest_year,
       (SELECT MIN(month) FROM core.monthly m WHERE m.area = d.area) AS first_month,
       (SELECT MAX(month) FROM core.monthly m WHERE m.area = d.area) AS latest_month
FROM core.dim_area d
ORDER BY d.sort_order;

SELECT 'core.yearly' AS table_name, COUNT(*) AS rows FROM core.yearly
UNION ALL SELECT 'core.monthly', COUNT(*) FROM core.monthly;
