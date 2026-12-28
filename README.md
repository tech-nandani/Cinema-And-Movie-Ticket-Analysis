# CineScope — Indian Cinema Box Office Performance & Business Analysis

A Business Intelligence project analysing **2025 Indian cinema box-office performance** across **Bollywood, Tollywood, Kollywood, Sandalwood, and Mollywood** using **MySQL**, **SQL**, and **Microsoft Power BI** (PBIP/PBIR/TMDL).

- **Submitted By:** Devisri Chirraboina & Nandani Singh
- **Project Guide:** Mohini Ma'am
- **Domain:** Business Intelligence

---

## Repository Structure

| Path | Description |
|---|---|
| `CineScope_PBIP/` | Native Power BI Project (`CineScope.pbip`) — **6 glassmorphism dashboard pages**, 62 visuals (9 chart types), 31 smart DAX measures (auto single-source & Top 5), live MySQL connection |
| `CineScope_Full_Backup.sql` | Full MySQL dump of `cinescope` (6 tables, 4 views, 1 stored procedure `sp_populate_calendar`) |
| `verify_cinescope.sql` | Read-only verification queries for tables, views, procedure, and row counts |
| `import_and_verify.ps1` | One-step PowerShell importer (securely prompts for local MySQL `root` password) |
| `cinescope_analysis_queries.sql` | 10 read-only analytical SQL queries aligned with the synopsis & viva |
| `cinescope_powerquery.m` | Power Query (M) snippets for the 4 pre-built MySQL views |
| `CineScope_NavyBlue_Theme.json` | Custom Navy Blue Glassmorphism Power BI theme |
| `cinescope_glass_bg.png` | `1920×1080` cinema glassmorphism canvas wallpaper |
| `DAX_Measures.md` | DAX KPI measures cheat sheet |
| `cinescope_dashboard.html` + `cinescope_data.js` | Offline interactive Navy Blue glassmorphism HTML backup dashboard |

---

## Teammate Setup Guide (5 Minutes)

### 1. Prerequisites
- **MySQL Server `8.0.16+`** (exported from `26.10.0`)
- **MySQL Workbench**
- **Microsoft Power BI Desktop** (x64, latest)
- **MySQL Connector/NET** (matching your MySQL Server version, from `dev.mysql.com/downloads/connector/net/`)

### 2. Import the `cinescope` Database
Run in PowerShell inside the cloned repo folder (or open `CineScope_Full_Backup.sql` in MySQL Workbench and click Execute):
```powershell
powershell -ExecutionPolicy Bypass -File ".\import_and_verify.ps1"
```
Verify exact row counts:
- `dim_sources`: **3** (`Sacnilk`, `Box Office India`, `Bollywood Hungama`)
- `dim_calendar`: **365**
- `dim_movies`: **20**
- `fact_movie_budgets`: **34**
- `fact_box_office_records`: **206**
- `fact_daily_collections`: **35**

Plus **4 views** (`vw_pbi_movie_summary`, `vw_pbi_daily_trends`, `vw_pbi_budget_vs_collection`, `vw_pbi_source_comparison`) and **1 stored procedure** (`sp_populate_calendar`).

### 3. Open the Power BI Project
1. Double-click **`CineScope_PBIP\CineScope.pbip`**.
2. Click **Refresh** on the Home ribbon.
3. In the login popup, click the **`Database`** tab (not `Windows`!) → enter your own local `root` username and password → **Connect**.
4. *(Note: Local data cache `cache.abf` and `localSettings.json` are excluded via `.gitignore`, so each teammate loads data from their own local MySQL instance.)*

---

## Dashboard Pages (`CineScope.pbip`)
1. **1. Industry Overview** — Single-source KPIs, Industry Pie, Quarterly Column, Top 5 Worldwide Gross
2. **2. Movie Performance** — Verdict Tier Donut, Top 5 Lifetime India Net, Opening Day Funnel, Opening Weekend Bar
3. **3. Collection Trends** — Verified 7-day Daily Net, Occupancy %, Show Count Area, Avg Revenue/Show
4. **4. Industry & Language** — India vs Overseas Gross, Language Donut, Monthly Area Trend, Top 5 Genre Treemap
5. **5. Budget & Insights** — Same-source Budget vs WW Gross, Recovery Multiple Funnel, Scatter Plot, Verdict Multiple Column
6. **6. Source Comparison** — Sacnilk vs Box Office India vs Bollywood Hungama, Spread Bar, Variance % Funnel

---

## Data Integrity Rules (from Project Synopsis)
- **Never commit passwords** or credentials to Git.
- Missing figures are stored as **`NULL`**, never fabricated.
- Source figures are **never blindly summed or averaged together** (`_Measures.tmdl` defaults to `Sacnilk` / `All Languages`, `Same Source`, and `Lifetime Worldwide Gross` automatically).
- Collection-to-budget multiples are comparison indicators only — **not** actual net profit or ROI.
- Daily collection and occupancy analysis is restricted to the 5 movies with verified 7-day data.

---

## Git Collaboration Workflow
```powershell
# Always pull BEFORE opening Power BI Desktop
git pull

# Make edits in Power BI Desktop, press Ctrl+S, then close Power BI Desktop
git status
git add .
git commit -m "Describe your change"
git push
```
> **Tip:** Both teammates should avoid editing the same Power BI page at the exact same time to prevent PBIR JSON merge conflicts.
