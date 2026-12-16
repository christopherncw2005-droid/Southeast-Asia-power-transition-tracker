-- 13_q4_emissions_intensity.sql
-- Q4. Emissions intensity: grams of CO2e per kWh generated, over time and against the world average.
-- Ember reports overall intensity on the 'Total generation' row.

CREATE VIEW analysis.q4_intensity_trend AS
SELECT y.area, d.area_role, y.year,
       ROUND(y.intensity_g_kwh, 1)  AS intensity_g_kwh,
       ROUND(y.emissions_mtco2e, 2) AS emissions_mtco2e,
       ROUND(y.generation_twh, 2)   AS generation_twh
FROM core.yearly y JOIN core.dim_area d ON d.area = y.area
WHERE y.source = 'Total generation';

CREATE VIEW analysis.q4_intensity_summary AS
WITH t AS (SELECT * FROM analysis.q4_intensity_trend),
world AS (SELECT year, intensity_g_kwh FROM t WHERE area = 'World')
SELECT d.area, d.area_role,
       MAX(t.intensity_g_kwh) FILTER (WHERE t.year = 2015) AS intensity_2015,
       MAX(t.intensity_g_kwh) FILTER (WHERE t.year = 2024) AS intensity_2024,
       ROUND(100 * (MAX(t.intensity_g_kwh) FILTER (WHERE t.year = 2024)
                  / NULLIF(MAX(t.intensity_g_kwh) FILTER (WHERE t.year = 2015), 0) - 1), 1) AS change_2015_2024_pct,
       ROUND(MAX(t.intensity_g_kwh) FILTER (WHERE t.year = 2024)
           - (SELECT intensity_g_kwh FROM world WHERE year = 2024), 1)                     AS vs_world_2024_g_kwh,
       MAX(t.emissions_mtco2e) FILTER (WHERE t.year = 2015) AS emissions_2015_mt,
       MAX(t.emissions_mtco2e) FILTER (WHERE t.year = 2024) AS emissions_2024_mt
FROM core.dim_area d JOIN t ON t.area = d.area
GROUP BY d.area, d.area_role, d.sort_order
ORDER BY d.sort_order;
