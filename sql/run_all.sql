-- run_all.sql: build everything from the raw Ember files.
-- From the repository root:
--   psql -d asean_power -f sql/run_all.sql

\set ON_ERROR_STOP on
\echo '== 1/4 schema and raw load'
\ir 00_schema.sql
\ir 01_load_raw.sql
\echo '== 2/4 core tables and quality checks'
\ir 02_core_tables.sql
\ir 03_quality_checks.sql
\echo '== 3/4 analysis views'
\ir 10_q1_clean_share.sql
\ir 11_q2_demand_growth.sql
\ir 12_q3_solar_wind.sql
\ir 13_q4_emissions_intensity.sql
\ir 14_monthly_seasonality.sql
\echo '== 4/4 exports for Excel and Power BI'
\ir 20_exports.sql
\echo 'Done. CSVs are in exports/.'
