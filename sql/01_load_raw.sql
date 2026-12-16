-- 01_load_raw.sql
-- Run from the repository root (psql resolves \copy paths from the current folder).
-- Empty fields in the CSVs load as NULL.

\copy raw.ember_yearly  FROM 'data/raw/release_generation_yearly_global.csv'  WITH (FORMAT csv, HEADER true)
\copy raw.ember_monthly FROM 'data/raw/release_generation_monthly_global.csv' WITH (FORMAT csv, HEADER true)

SELECT 'raw.ember_yearly'  AS table_name, COUNT(*) AS rows FROM raw.ember_yearly
UNION ALL
SELECT 'raw.ember_monthly', COUNT(*) FROM raw.ember_monthly;
