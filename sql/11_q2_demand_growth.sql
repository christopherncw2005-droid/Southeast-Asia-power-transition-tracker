-- 11_q2_demand_growth.sql
-- Q2. What met the new demand? Between 2015 and 2024, how much of each country's added
-- electricity demand was supplied by clean sources, and how much by coal and gas.
--
-- share_of_growth_from_clean = change in clean generation / change in demand.
-- It can exceed 100% when fossil generation fell, and is NULL when demand did not grow.

CREATE VIEW analysis.q2_demand_growth AS
WITH pivot AS (
    SELECT area, year,
           MAX(generation_twh) FILTER (WHERE source = 'Demand')         AS demand,
           MAX(generation_twh) FILTER (WHERE source = 'Clean')          AS clean,
           MAX(generation_twh) FILTER (WHERE source = 'Fossil')         AS fossil,
           MAX(generation_twh) FILTER (WHERE source = 'Coal')           AS coal,
           MAX(generation_twh) FILTER (WHERE source = 'Gas')            AS gas,
           MAX(generation_twh) FILTER (WHERE source = 'Wind and solar') AS wind_solar,
           COALESCE(MAX(generation_twh) FILTER (WHERE source = 'Net imports'), 0) AS net_imports
    FROM core.yearly
    GROUP BY area, year
),
delta AS (
    SELECT a.area,
           a.demand AS demand_2015, b.demand AS demand_2024,
           b.demand - a.demand           AS demand_growth_twh,
           b.clean - a.clean             AS clean_growth_twh,
           b.fossil - a.fossil           AS fossil_growth_twh,
           b.coal - a.coal               AS coal_growth_twh,
           b.gas - a.gas                 AS gas_growth_twh,
           b.wind_solar - a.wind_solar   AS wind_solar_growth_twh,
           b.net_imports - a.net_imports AS net_imports_change_twh
    FROM pivot a JOIN pivot b ON b.area = a.area AND a.year = 2015 AND b.year = 2024
)
SELECT d.area, d.area_role,
       ROUND(x.demand_2015, 1)                                     AS demand_2015_twh,
       ROUND(x.demand_2024, 1)                                     AS demand_2024_twh,
       ROUND(x.demand_growth_twh, 1)                               AS demand_growth_twh,
       ROUND(100 * x.demand_growth_twh / NULLIF(x.demand_2015, 0), 1) AS demand_growth_pct,
       ROUND(x.clean_growth_twh, 1)                                AS clean_growth_twh,
       ROUND(x.fossil_growth_twh, 1)                               AS fossil_growth_twh,
       ROUND(x.coal_growth_twh, 1)                                 AS coal_growth_twh,
       ROUND(x.gas_growth_twh, 1)                                  AS gas_growth_twh,
       ROUND(x.wind_solar_growth_twh, 1)                           AS wind_solar_growth_twh,
       ROUND(x.net_imports_change_twh, 1)                          AS net_imports_change_twh,
       CASE WHEN x.demand_growth_twh > 0
            THEN ROUND(100 * x.clean_growth_twh / x.demand_growth_twh, 1) END AS share_of_growth_from_clean_pct,
       CASE WHEN x.demand_growth_twh > 0
            THEN ROUND(100 * x.coal_growth_twh / x.demand_growth_twh, 1) END  AS share_of_growth_from_coal_pct
FROM delta x JOIN core.dim_area d ON d.area = x.area
ORDER BY d.sort_order;
