-- 14_monthly_seasonality.sql
-- Bonus. Seasonal patterns from the monthly data. Ember publishes monthly figures for only five
-- ASEAN members (Malaysia, Philippines, Singapore, Thailand, Vietnam), so Indonesia is not here.
-- Only complete calendar years (all 12 months present) are used.
-- Monthly figures come from different (often grid-only) sources than the yearly series, so a
-- 12-month total can differ from the yearly figure; compare monthly with monthly only.

CREATE VIEW analysis.q5_monthly_profile AS
WITH full_years AS (
    SELECT area, EXTRACT(YEAR FROM month)::INT AS yr
    FROM core.monthly WHERE source = 'Total generation'
    GROUP BY area, EXTRACT(YEAR FROM month)
    HAVING COUNT(*) = 12
)
SELECT m.area, d.area_role,
       EXTRACT(MONTH FROM m.month)::INT  AS month_of_year,
       TO_CHAR(MIN(m.month), 'Mon')      AS month_name,
       m.source,
       ROUND(AVG(m.share_pct), 1)        AS avg_share_pct,
       ROUND(AVG(m.generation_twh), 3)   AS avg_generation_twh,
       COUNT(*)                          AS years_averaged
FROM core.monthly m
JOIN core.dim_area d ON d.area = m.area
JOIN full_years f ON f.area = m.area AND f.yr = EXTRACT(YEAR FROM m.month)
WHERE m.source IN ('Hydro', 'Solar', 'Wind', 'Coal', 'Gas', 'Clean')
  AND EXTRACT(YEAR FROM m.month) >= 2019
GROUP BY m.area, d.area_role, EXTRACT(MONTH FROM m.month), m.source;

-- Clean share over the latest 12 months against the 12 months before (where both are complete)
CREATE VIEW analysis.q5_latest_12_months AS
WITH t AS (
    SELECT area, month,
           MAX(generation_twh) FILTER (WHERE source = 'Clean')            AS clean,
           MAX(generation_twh) FILTER (WHERE source = 'Total generation') AS total
    FROM core.monthly GROUP BY area, month
),
last_month AS (SELECT area, MAX(month) AS last_m FROM t GROUP BY area)
SELECT t.area, l.last_m AS latest_month,
       ROUND(100 * SUM(t.clean) FILTER (WHERE t.month >  l.last_m - INTERVAL '12 months')
                 / SUM(t.total) FILTER (WHERE t.month >  l.last_m - INTERVAL '12 months'), 1) AS clean_share_last_12m,
       ROUND(100 * SUM(t.clean) FILTER (WHERE t.month <= l.last_m - INTERVAL '12 months'
                                          AND t.month >  l.last_m - INTERVAL '24 months')
                 / SUM(t.total) FILTER (WHERE t.month <= l.last_m - INTERVAL '12 months'
                                          AND t.month >  l.last_m - INTERVAL '24 months'), 1) AS clean_share_prior_12m
FROM t JOIN last_month l ON l.area = t.area
GROUP BY t.area, l.last_m;
