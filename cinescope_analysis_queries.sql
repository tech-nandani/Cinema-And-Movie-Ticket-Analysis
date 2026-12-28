-- ============================================================
-- CineScope: Analytical SQL Query Pack (Read-Only)
-- Database: cinescope
-- Aligned with Project Synopsis (Modules 5, KPIs, 6 Dashboard Pages)
-- Note: Figures from different sources are kept separate and never
--       blindly summed or averaged together.
-- ============================================================

USE cinescope;

-- ------------------------------------------------------------
-- 1. INDUSTRY OVERVIEW (Page 1)
--    Movie count, India Net, WW Gross & Avg Opening Day by Industry
--    Using Sacnilk as a single consistent source (All Languages)
-- ------------------------------------------------------------
SELECT
    industry,
    COUNT(DISTINCT movie_id)                    AS movies_analysed,
    ROUND(SUM(lifetime_india_net_cr), 2)        AS total_india_net_cr,
    ROUND(SUM(lifetime_worldwide_gross_cr), 2)  AS total_ww_gross_cr,
    ROUND(AVG(opening_day_india_net_cr), 2)     AS avg_opening_day_cr
FROM vw_pbi_movie_summary
WHERE source_name = 'Sacnilk'
  AND language_scope = 'All Languages'
GROUP BY industry
ORDER BY total_ww_gross_cr DESC;

-- ------------------------------------------------------------
-- 2. QUARTERLY RELEASE & COLLECTION TREND (Page 1 & Page 4)
-- ------------------------------------------------------------
SELECT
    quarter_label,
    COUNT(DISTINCT movie_id)                    AS movies_released,
    ROUND(SUM(lifetime_india_net_cr), 2)        AS total_india_net_cr,
    ROUND(SUM(lifetime_worldwide_gross_cr), 2)  AS total_ww_gross_cr
FROM vw_pbi_movie_summary
WHERE source_name = 'Sacnilk'
  AND language_scope = 'All Languages'
GROUP BY quarter_label
ORDER BY quarter_label;

-- ------------------------------------------------------------
-- 3. TOP & BOTTOM PERFORMING MOVIES (Page 2)
-- ------------------------------------------------------------
SELECT
    title,
    industry,
    primary_language,
    release_date,
    opening_day_india_net_cr,
    opening_weekend_india_net_cr,
    opening_weekend_days,
    lifetime_india_net_cr,
    lifetime_worldwide_gross_cr,
    raw_reported_verdict,
    standardized_verdict_tier
FROM vw_pbi_movie_summary
WHERE source_name = 'Sacnilk'
  AND language_scope = 'All Languages'
ORDER BY lifetime_worldwide_gross_cr DESC;

-- ------------------------------------------------------------
-- 4. VERDICT TIER DISTRIBUTION (Hit/Flop Breakdown - Page 2)
-- ------------------------------------------------------------
SELECT
    standardized_verdict_tier,
    COUNT(DISTINCT movie_id) AS movie_count
FROM vw_pbi_movie_summary
WHERE source_name = 'Sacnilk'
  AND language_scope = 'All Languages'
GROUP BY standardized_verdict_tier
ORDER BY movie_count DESC;

-- ------------------------------------------------------------
-- 5. DAILY COLLECTION, DROP % & OCCUPANCY TRENDS (Page 3)
--    Covers only movies with verified 7-day Sacnilk data
-- ------------------------------------------------------------
SELECT
    title,
    day_number,
    collection_date,
    day_of_week,
    is_weekend,
    india_net_inr_cr,
    prev_day_india_net_cr,
    daily_change_pct,
    cumulative_india_net_cr,
    show_count,
    overall_occupancy_pct,
    avg_india_net_per_reported_show_lakhs
FROM vw_pbi_daily_trends
ORDER BY title, day_number;

-- ------------------------------------------------------------
-- 6. PRIMARY LANGUAGE-WISE & DOMESTIC vs OVERSEAS SPLIT (Page 4)
-- ------------------------------------------------------------
SELECT
    primary_language,
    COUNT(DISTINCT movie_id)                        AS movies_analysed,
    ROUND(SUM(lifetime_india_gross_cr), 2)          AS india_gross_cr,
    ROUND(SUM(lifetime_overseas_gross_cr), 2)       AS overseas_gross_cr,
    ROUND(SUM(lifetime_worldwide_gross_cr), 2)      AS worldwide_gross_cr
FROM vw_pbi_movie_summary
WHERE source_name = 'Sacnilk'
  AND language_scope = 'All Languages'
GROUP BY primary_language
ORDER BY worldwide_gross_cr DESC;

-- ------------------------------------------------------------
-- 7. BUDGET VS COLLECTION (Same-Source Only - Page 5)
--    Note: Multiples are comparison indicators, NOT net profit/ROI
-- ------------------------------------------------------------
SELECT
    title,
    industry,
    budget_source_name,
    budget_inr_crore,
    analyst_budget_tier,
    lifetime_india_net_cr,
    lifetime_ww_gross_cr,
    india_net_to_budget_multiple_x,
    ww_gross_to_budget_multiple_x,
    reported_verdict
FROM vw_pbi_budget_vs_collection
WHERE source_alignment_flag = 'Same Source'
  AND budget_inr_crore IS NOT NULL
ORDER BY ww_gross_to_budget_multiple_x DESC;

-- ------------------------------------------------------------
-- 8. BUDGET TIER SUMMARY (Same-Source - Page 5)
-- ------------------------------------------------------------
SELECT
    analyst_budget_tier,
    COUNT(DISTINCT movie_id)                        AS movie_count,
    ROUND(AVG(budget_inr_crore), 2)                 AS avg_budget_cr,
    ROUND(AVG(ww_gross_to_budget_multiple_x), 2)    AS avg_ww_multiple_x
FROM vw_pbi_budget_vs_collection
WHERE source_alignment_flag = 'Same Source'
  AND budget_inr_crore IS NOT NULL
GROUP BY analyst_budget_tier
ORDER BY avg_budget_cr;

-- ------------------------------------------------------------
-- 9. SOURCE COMPARISON & LARGEST VARIANCES (Page 6)
--    Compares Sacnilk vs Box Office India vs Bollywood Hungama
-- ------------------------------------------------------------
SELECT
    title,
    industry,
    metric_type,
    reporting_period,
    sacnilk_cr,
    boi_cr,
    bollywood_hungama_cr,
    active_source_count,
    variance_spread_cr,
    variance_pct
FROM vw_pbi_source_comparison
WHERE active_source_count >= 2
ORDER BY variance_pct DESC
LIMIT 20;

-- ------------------------------------------------------------
-- 10. DATA QUALITY CHECK: UNAVAILABLE BUDGETS & NULL OVERSEAS
--     Supports Synopsis Section 13 (missing stored as NULL)
-- ------------------------------------------------------------
SELECT
    m.title,
    s.source_name,
    b.budget_inr_crore,
    b.budget_status
FROM fact_movie_budgets b
JOIN dim_movies m  ON b.movie_id = m.movie_id
JOIN dim_sources s ON b.source_id = s.source_id
WHERE b.is_latest = 1
  AND (b.budget_inr_crore IS NULL OR b.budget_status = 'Unavailable')
ORDER BY m.title, s.source_name;
