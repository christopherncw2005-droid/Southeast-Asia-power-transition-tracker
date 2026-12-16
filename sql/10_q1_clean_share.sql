-- 10_q1_clean_share.sql
-- Q1. Who is moving fastest? Change in each country's clean share of generation, 2015 -> 2024.
-- 2024 is the latest year with data for all ten members (Brunei, Laos and Myanmar stop there).

CREATE VIEW analysis.q1_clean_share AS
WITH pivot AS (
    SELECT area, year,
           MAX(share_pct) FILTER (WHERE source = 'Clean')          AS clean_pct,
           MAX(share_pct) FILTER (WHERE source = 'Wind and solar') AS wind_solar_pct,
           MAX(share_pct) FILTER (WHERE source = 'Coal')           AS coal_pct,
           MAX(share_pct) FILTER (WHERE source = 'Gas')            AS gas_pct,
           MAX(share_pct) FILTER (WHERE source = 'Hydro')          AS hydro_pct
    FROM core.yearly
    GROUP BY area, year
),
latest AS (
    SELECT area, MAX(year) AS latest_year FROM core.yearly GROUP BY area
)
SELECT d.area, d.area_role, d.subregion,
       ROUND(p15.clean_pct, 1)                                   AS clean_share_2015,
       ROUND(p24.clean_pct, 1)                                   AS clean_share_2024,
       ROUND(p24.clean_pct - p15.clean_pct, 1)                   AS clean_change_pp,
       ROUND(p15.wind_solar_pct, 1)                              AS wind_solar_share_2015,
       ROUND(p24.wind_solar_pct, 1)                              AS wind_solar_share_2024,
       ROUND(p24.wind_solar_pct - p15.wind_solar_pct, 1)         AS wind_solar_change_pp,
       ROUND(p15.coal_pct, 1)                                    AS coal_share_2015,
       ROUND(p24.coal_pct, 1)                                    AS coal_share_2024,
       ROUND(p24.coal_pct - p15.coal_pct, 1)                     AS coal_change_pp,
       l.latest_year,
       ROUND(pl.clean_pct, 1)                                    AS clean_share_latest,
       CASE WHEN d.area_role = 'ASEAN member'
            THEN RANK() OVER (PARTITION BY d.area_role ORDER BY p24.clean_pct - p15.clean_pct DESC)
       END                                                       AS rank_by_clean_change
FROM core.dim_area d
JOIN latest l ON l.area = d.area
JOIN pivot p15 ON p15.area = d.area AND p15.year = 2015
JOIN pivot p24 ON p24.area = d.area AND p24.year = 2024
JOIN pivot pl  ON pl.area  = d.area AND pl.year  = l.latest_year
ORDER BY d.sort_order;

-- Clean, wind+solar and coal shares for every area and year, for trend charts
CREATE VIEW analysis.q1_share_trend AS
SELECT y.area, d.area_role, y.year,
       MAX(y.share_pct) FILTER (WHERE y.source = 'Clean')          AS clean_pct,
       MAX(y.share_pct) FILTER (WHERE y.source = 'Wind and solar') AS wind_solar_pct,
       MAX(y.share_pct) FILTER (WHERE y.source = 'Coal')           AS coal_pct,
       MAX(y.share_pct) FILTER (WHERE y.source = 'Gas')            AS gas_pct
FROM core.yearly y JOIN core.dim_area d ON d.area = y.area
GROUP BY y.area, d.area_role, y.year;
