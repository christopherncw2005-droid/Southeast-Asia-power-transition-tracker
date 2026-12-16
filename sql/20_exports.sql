-- 20_exports.sql
-- Tidy tables for Excel and Power BI, written to exports/ (run from the repository root).
-- Power BI model: fact_yearly and fact_monthly link to dim_area (area) and dim_source (source).

CREATE VIEW analysis.country_summary AS
SELECT q1.area, q1.area_role, q1.subregion, q1.latest_year,
       q1.clean_share_2015, q1.clean_share_2024, q1.clean_change_pp, q1.clean_share_latest,
       q1.wind_solar_share_2015, q1.wind_solar_share_2024,
       q1.coal_share_2015, q1.coal_share_2024,
       q2.demand_2015_twh, q2.demand_2024_twh, q2.demand_growth_pct,
       q2.share_of_growth_from_clean_pct, q2.share_of_growth_from_coal_pct,
       q4.intensity_2015, q4.intensity_2024, q4.change_2015_2024_pct AS intensity_change_pct,
       q4.vs_world_2024_g_kwh,
       sol.capacity_2024_gw AS solar_capacity_2024_gw,
       wnd.capacity_2024_gw AS wind_capacity_2024_gw
FROM analysis.q1_clean_share q1
JOIN analysis.q2_demand_growth q2 ON q2.area = q1.area
JOIN analysis.q4_intensity_summary q4 ON q4.area = q1.area
LEFT JOIN analysis.q3_solar_wind_summary sol ON sol.area = q1.area AND sol.source = 'Solar'
LEFT JOIN analysis.q3_solar_wind_summary wnd ON wnd.area = q1.area AND wnd.source = 'Wind';

\copy (SELECT area, iso3, area_role, subregion, sort_order FROM core.dim_area ORDER BY sort_order) TO 'exports/dim_area.csv' WITH (FORMAT csv, HEADER true)
\copy (SELECT * FROM core.dim_source ORDER BY sort_order) TO 'exports/dim_source.csv' WITH (FORMAT csv, HEADER true)
\copy (SELECT * FROM core.yearly ORDER BY area, year, source) TO 'exports/fact_yearly.csv' WITH (FORMAT csv, HEADER true)
\copy (SELECT * FROM core.monthly ORDER BY area, month, source) TO 'exports/fact_monthly.csv' WITH (FORMAT csv, HEADER true)
\copy (SELECT * FROM analysis.country_summary) TO 'exports/country_summary.csv' WITH (FORMAT csv, HEADER true)
\copy (SELECT * FROM analysis.q3_solar_wind_yearly WHERE year >= 2010 ORDER BY area, source, year) TO 'exports/solar_wind_yearly.csv' WITH (FORMAT csv, HEADER true)
\copy (SELECT * FROM analysis.q5_monthly_profile ORDER BY area, source, month_of_year) TO 'exports/monthly_profile.csv' WITH (FORMAT csv, HEADER true)
\copy (SELECT * FROM analysis.quality_checks) TO 'exports/quality_checks.csv' WITH (FORMAT csv, HEADER true)
