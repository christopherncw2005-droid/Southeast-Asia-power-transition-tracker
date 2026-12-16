-- 12_q3_solar_wind.sql
-- Q3. Solar and wind take-off: capacity built against electricity actually generated.
--
-- Capacity is reported at the end of each year, so plants added during the year only run for
-- part of it. Capacity factor therefore uses the average of this year's and last year's capacity:
--   capacity_factor = generation (TWh) * 1000 / (average capacity (GW) * 8760 hours)
-- It is left NULL when average capacity is below 0.05 GW, where the ratio is too noisy to read.
-- Capacity data ends in 2024 for Indonesia and Vietnam (see quality checks).

CREATE VIEW analysis.q3_solar_wind_yearly AS
WITH base AS (
    SELECT area, year, source, generation_twh, capacity_gw,
           LAG(capacity_gw) OVER (PARTITION BY area, source ORDER BY year) AS prev_capacity_gw
    FROM core.yearly
    WHERE source IN ('Solar', 'Wind')
)
SELECT b.area, d.area_role, b.year, b.source,
       b.generation_twh,
       b.capacity_gw,
       ROUND(b.capacity_gw - b.prev_capacity_gw, 3) AS capacity_added_gw,
       CASE WHEN (b.capacity_gw + b.prev_capacity_gw) / 2 >= 0.05
            THEN ROUND(100 * b.generation_twh * 1000 / (((b.capacity_gw + b.prev_capacity_gw) / 2) * 8760), 1)
       END AS capacity_factor_pct
FROM base b JOIN core.dim_area d ON d.area = b.area;

CREATE VIEW analysis.q3_solar_wind_summary AS
WITH s AS (SELECT * FROM analysis.q3_solar_wind_yearly),
peak AS (
    SELECT DISTINCT ON (area, source) area, source, year AS peak_build_year, capacity_added_gw AS peak_added_gw
    FROM s WHERE capacity_added_gw > 0
    ORDER BY area, source, capacity_added_gw DESC
)
SELECT d.area, d.area_role, src.source,
       MAX(s.capacity_gw)     FILTER (WHERE s.year = 2015)                          AS capacity_2015_gw,
       MAX(s.capacity_gw)     FILTER (WHERE s.year = 2024)                          AS capacity_2024_gw,
       ROUND(MAX(s.capacity_gw) FILTER (WHERE s.year = 2024)
           - MAX(s.capacity_gw) FILTER (WHERE s.year = 2015), 2)                    AS added_2015_2024_gw,
       MAX(s.generation_twh)  FILTER (WHERE s.year = 2024)                          AS generation_2024_twh,
       ROUND(AVG(s.capacity_factor_pct) FILTER (WHERE s.year BETWEEN 2022 AND 2024), 1) AS avg_capacity_factor_2022_2024_pct,
       p.peak_build_year, p.peak_added_gw,
       -- Utility solar rarely averages above ~30% and wind above ~45%; higher values usually mean
       -- capacity is under-reported (e.g. off-grid or unrecorded plants). Flag them rather than drop them.
       CASE WHEN AVG(s.capacity_factor_pct) FILTER (WHERE s.year BETWEEN 2022 AND 2024)
                 > CASE src.source WHEN 'Solar' THEN 30 ELSE 45 END
            THEN 'check: implausibly high' END AS capacity_factor_flag
FROM core.dim_area d
CROSS JOIN (VALUES ('Solar'), ('Wind')) src(source)
LEFT JOIN s ON s.area = d.area AND s.source = src.source
LEFT JOIN peak p ON p.area = d.area AND p.source = src.source
GROUP BY d.area, d.area_role, d.sort_order, src.source, p.peak_build_year, p.peak_added_gw
ORDER BY src.source, d.sort_order;
