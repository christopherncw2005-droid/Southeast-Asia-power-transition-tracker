-- 03_quality_checks.sql
-- Each check counts the rows that break a rule. Every count should be 0, except:
--   "Solar and wind with generation have a capacity figure" fails for 4 rows: Indonesia and Vietnam
--   2025, where Ember has not yet published capacity. Capacity analysis therefore stops at 2024.

CREATE VIEW analysis.quality_checks AS
WITH fuels AS (
    SELECT y.area, y.year, SUM(y.generation_twh) AS fuel_sum
    FROM core.yearly y JOIN core.dim_source s ON s.source = y.source
    WHERE s.source_group IN ('Clean', 'Fossil')
    GROUP BY y.area, y.year
),
totals AS (
    SELECT area, year,
           MAX(generation_twh) FILTER (WHERE source = 'Total generation') AS total_gen,
           MAX(generation_twh) FILTER (WHERE source = 'Demand')           AS demand,
           MAX(generation_twh) FILTER (WHERE source = 'Net imports')      AS net_imports,
           MAX(generation_twh) FILTER (WHERE source = 'Clean')            AS clean,
           MAX(generation_twh) FILTER (WHERE source = 'Fossil')           AS fossil
    FROM core.yearly GROUP BY area, year
),
shares AS (
    SELECT y.area, y.year, SUM(y.share_pct) AS share_sum
    FROM core.yearly y JOIN core.dim_source s ON s.source = y.source
    WHERE s.source_group IN ('Clean', 'Fossil')
    GROUP BY y.area, y.year
)
SELECT 'Fuels add up to total generation (within 0.01 TWh)' AS check_name,
       COUNT(*) FILTER (WHERE ABS(f.fuel_sum - t.total_gen) > 0.01) AS failing_rows,
       COUNT(*) AS rows_checked
FROM fuels f JOIN totals t USING (area, year)
UNION ALL
SELECT 'Clean + fossil = total generation (within 0.01 TWh)',
       COUNT(*) FILTER (WHERE ABS(clean + fossil - total_gen) > 0.01), COUNT(*)
FROM totals
UNION ALL
SELECT 'Total generation + net imports = demand (within 0.01 TWh)',
       COUNT(*) FILTER (WHERE ABS(total_gen + COALESCE(net_imports, 0) - demand) > 0.01), COUNT(*)
FROM totals WHERE demand IS NOT NULL
UNION ALL
SELECT 'Fuel shares add up to 100% (within 0.1 points)',
       COUNT(*) FILTER (WHERE ABS(share_sum - 100) > 0.1), COUNT(*)
FROM shares
UNION ALL
SELECT 'No negative generation for any fuel',
       COUNT(*) FILTER (WHERE y.generation_twh < 0), COUNT(*)
FROM core.yearly y JOIN core.dim_source s ON s.source = y.source WHERE s.source_group IN ('Clean', 'Fossil')
UNION ALL
SELECT 'Solar and wind with generation have a capacity figure',
       COUNT(*) FILTER (WHERE generation_twh > 0 AND capacity_gw IS NULL), COUNT(*)
FROM core.yearly WHERE source IN ('Solar', 'Wind')
UNION ALL
SELECT 'Every ASEAN member has every year 2015-2024',
       (SELECT COUNT(*) FROM core.dim_area d CROSS JOIN generate_series(2015, 2024) g(year)
         WHERE d.area_role = 'ASEAN member'
           AND NOT EXISTS (SELECT 1 FROM core.yearly y WHERE y.area = d.area AND y.year = g.year
                           AND y.source = 'Total generation')),
       10 * 10
UNION ALL
SELECT 'Monthly: fuels add up to total generation (within 0.01 TWh)',
       COUNT(*) FILTER (WHERE ABS(fuel_sum - total_gen) > 0.01), COUNT(*)
FROM (
    SELECT m.area, m.month,
           SUM(m.generation_twh) FILTER (WHERE s.source_group IN ('Clean', 'Fossil')) AS fuel_sum,
           MAX(m.generation_twh) FILTER (WHERE m.source = 'Total generation')        AS total_gen
    FROM core.monthly m JOIN core.dim_source s ON s.source = m.source
    GROUP BY m.area, m.month
) mm;

SELECT * FROM analysis.quality_checks;
SELECT * FROM core.area_coverage;
