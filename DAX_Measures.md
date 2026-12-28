# CineScope — Power BI DAX Measures Cheat Sheet

All measures below match the exact column names of the 4 pre-built MySQL views in `cinescope`:
- `vw_pbi_movie_summary`
- `vw_pbi_daily_trends`
- `vw_pbi_budget_vs_collection`
- `vw_pbi_source_comparison`

> [!IMPORTANT]
> **Avoid duplicate counting (Synopsis Section 8 & 13):**
> Never sum across different sources (`Sacnilk`, `Box Office India`, `Bollywood Hungama`) or mix `All Languages` with single-language sub-totals (`Tamil`, `Malayalam`, `Hindi`). Always add a **Source** slicer (default to one source, e.g. `Sacnilk`) and filter `language_scope = "All Languages"` on summary pages.

Create a blank table in Power BI (`_Measures`) using **Enter Data** and place these measures inside it.

---

## 1. Core KPIs (`vw_pbi_movie_summary`)

### Total Movies Analysed
```dax
Total Movies =
DISTINCTCOUNT ( vw_pbi_movie_summary[movie_id] )
```

### Total India Net Collection (₹ Cr)
```dax
Total India Net (Cr) =
CALCULATE (
    SUM ( vw_pbi_movie_summary[lifetime_india_net_cr] ),
    vw_pbi_movie_summary[language_scope] = "All Languages"
)
```

### Total Worldwide Gross Collection (₹ Cr)
```dax
Total Worldwide Gross (Cr) =
CALCULATE (
    SUM ( vw_pbi_movie_summary[lifetime_worldwide_gross_cr] ),
    vw_pbi_movie_summary[language_scope] = "All Languages"
)
```

### Total India Gross Collection (₹ Cr)
```dax
Total India Gross (Cr) =
CALCULATE (
    SUM ( vw_pbi_movie_summary[lifetime_india_gross_cr] ),
    vw_pbi_movie_summary[language_scope] = "All Languages"
)
```

### Total Overseas Gross Collection (₹ Cr)
```dax
Total Overseas Gross (Cr) =
CALCULATE (
    SUM ( vw_pbi_movie_summary[lifetime_overseas_gross_cr] ),
    vw_pbi_movie_summary[language_scope] = "All Languages"
)
```

### Average Opening Day Collection (₹ Cr)
```dax
Avg Opening Day (Cr) =
CALCULATE (
    AVERAGE ( vw_pbi_movie_summary[opening_day_india_net_cr] ),
    vw_pbi_movie_summary[language_scope] = "All Languages"
)
```

### Total Opening Weekend Collection (₹ Cr)
```dax
Opening Weekend Total (Cr) =
CALCULATE (
    SUM ( vw_pbi_movie_summary[opening_weekend_india_net_cr] ),
    vw_pbi_movie_summary[language_scope] = "All Languages"
)
```

### Avg Opening Weekend Collection (₹ Cr)
```dax
Avg Opening Weekend (Cr) =
CALCULATE (
    AVERAGE ( vw_pbi_movie_summary[opening_weekend_india_net_cr] ),
    vw_pbi_movie_summary[language_scope] = "All Languages"
)
```

### Overseas Share of Worldwide Gross (%)
```dax
Overseas Share % =
DIVIDE ( [Total Overseas Gross (Cr)], [Total Worldwide Gross (Cr)], 0 )
```
*(Format as Percentage, 1 decimal place.)*

### Movie Rank by Worldwide Gross (Selected Source)
```dax
WW Gross Rank =
RANKX (
    ALLSELECTED ( vw_pbi_movie_summary[title] ),
    [Total Worldwide Gross (Cr)],
    ,
    DESC,
    DENSE
)
```

---

## 2. Hit / Flop Distribution (`vw_pbi_movie_summary`)

### Movies in Selected Verdict Tier
```dax
Movies by Verdict Tier =
CALCULATE (
    DISTINCTCOUNT ( vw_pbi_movie_summary[movie_id] ),
    vw_pbi_movie_summary[language_scope] = "All Languages"
)
```

### Blockbuster & Hit Share (%)
```dax
Success Rate % =
VAR SuccessfulMovies =
    CALCULATE (
        DISTINCTCOUNT ( vw_pbi_movie_summary[movie_id] ),
        vw_pbi_movie_summary[language_scope] = "All Languages",
        vw_pbi_movie_summary[standardized_verdict_tier] IN { "Blockbuster Tier", "Hit Tier" }
    )
RETURN
    DIVIDE ( SuccessfulMovies, [Total Movies], 0 )
```

---

## 3. Daily Trends & Drop % (`vw_pbi_daily_trends`)

### Daily India Net (₹ Cr)
```dax
Daily India Net (Cr) =
SUM ( vw_pbi_daily_trends[india_net_inr_cr] )
```

### Daily India Gross (₹ Cr)
```dax
Daily India Gross (Cr) =
SUM ( vw_pbi_daily_trends[india_gross_inr_cr] )
```

### Average Day-over-Day Change (%)
```dax
Avg Daily Change % =
AVERAGE ( vw_pbi_daily_trends[daily_change_pct] ) / 100
```
*(In the SQL view, `daily_change_pct` is already multiplied by 100, e.g. `-45.93`. Dividing by 100 lets you format it cleanly as a Power BI Percentage.)*

### Avg Show Count
```dax
Avg Show Count =
AVERAGE ( vw_pbi_daily_trends[show_count] )
```

### Avg Overall Occupancy (%)
```dax
Avg Occupancy % =
AVERAGE ( vw_pbi_daily_trends[overall_occupancy_pct] ) / 100
```
*(Format as Percentage, 1 decimal place.)*

---

## 4. Budget vs Collection (`vw_pbi_budget_vs_collection`)

> [!NOTE]
> Use `source_alignment_flag = "Same Source"` when you want apples-to-apples comparisons where both budget and collection come from the same reporting platform. Collection-to-budget multiples are comparison indicators only — **not** net profit or actual ROI.

### Same-Source Total Budget (₹ Cr)
```dax
Total Budget Same Source (Cr) =
CALCULATE (
    SUM ( vw_pbi_budget_vs_collection[budget_inr_crore] ),
    vw_pbi_budget_vs_collection[source_alignment_flag] = "Same Source"
)
```

### Avg WW Gross to Budget Multiple (x)
```dax
Avg WW Gross / Budget (x) =
CALCULATE (
    AVERAGE ( vw_pbi_budget_vs_collection[ww_gross_to_budget_multiple_x] ),
    vw_pbi_budget_vs_collection[source_alignment_flag] = "Same Source"
)
```

### Avg India Net to Budget Multiple (x)
```dax
Avg India Net / Budget (x) =
CALCULATE (
    AVERAGE ( vw_pbi_budget_vs_collection[india_net_to_budget_multiple_x] ),
    vw_pbi_budget_vs_collection[source_alignment_flag] = "Same Source"
)
```

---

## 5. Source Comparison (`vw_pbi_source_comparison`)

### Avg Source Variance (%)
```dax
Avg Source Variance % =
AVERAGE ( vw_pbi_source_comparison[variance_pct] ) / 100
```
*(Format as Percentage, 1 decimal place.)*

### Max Source Spread (₹ Cr)
```dax
Max Variance Spread (Cr) =
MAX ( vw_pbi_source_comparison[variance_spread_cr] )
```

### Multi-Source Records Count
```dax
Comparable Records =
CALCULATE (
    COUNTROWS ( vw_pbi_source_comparison ),
    vw_pbi_source_comparison[active_source_count] >= 2
)
```

---

## Suggested Slicers per Page
- **Global:** `source_name` (single-select on Overview/Performance), `industry`, `primary_language`, `quarter_label`
- **Page 3 (Trends):** `title` (only movies with verified daily data: `Dhurandhar`, `Chhaava`, `Coolie`, `Kantara: A Legend Chapter-1`, `L2: Empuraan`)
- **Page 5 (Budget):** `source_alignment_flag`, `analyst_budget_tier`, `budget_source_name`
- **Page 6 (Sources):** `metric_type`, `reporting_period`, `active_source_count`
