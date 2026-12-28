USE cinescope;

-- 1. Confirm all 6 tables and 4 views exist
SHOW FULL TABLES;

-- 2. Confirm stored procedure sp_populate_calendar exists
SHOW PROCEDURE STATUS WHERE Db = 'cinescope';

-- 3. Confirm exact record counts across all 6 tables
SELECT 'dim_sources'             AS table_name, COUNT(*) AS row_count FROM dim_sources
UNION ALL
SELECT 'dim_calendar'            AS table_name, COUNT(*) AS row_count FROM dim_calendar
UNION ALL
SELECT 'dim_movies'              AS table_name, COUNT(*) AS row_count FROM dim_movies
UNION ALL
SELECT 'fact_movie_budgets'      AS table_name, COUNT(*) AS row_count FROM fact_movie_budgets
UNION ALL
SELECT 'fact_box_office_records' AS table_name, COUNT(*) AS row_count FROM fact_box_office_records
UNION ALL
SELECT 'fact_daily_collections'  AS table_name, COUNT(*) AS row_count FROM fact_daily_collections;
