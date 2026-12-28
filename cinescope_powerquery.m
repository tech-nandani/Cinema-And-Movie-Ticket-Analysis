// ============================================================
// CineScope — Power BI Power Query (M) Connection Snippets
// After installing MySQL Connector/NET and restarting Power BI:
// Get Data -> Blank Query -> Advanced Editor -> paste each block
// (Or simply use Get Data -> Database -> MySQL database -> localhost / cinescope)
// ============================================================

// 1. vw_pbi_movie_summary
let
    Source = MySQL.Database("localhost", "cinescope", [ReturnSingleDatabase=true]),
    View   = Source{[Schema="cinescope", Item="vw_pbi_movie_summary"]}[Data]
in
    View

// 2. vw_pbi_daily_trends
let
    Source = MySQL.Database("localhost", "cinescope", [ReturnSingleDatabase=true]),
    View   = Source{[Schema="cinescope", Item="vw_pbi_daily_trends"]}[Data]
in
    View

// 3. vw_pbi_budget_vs_collection
let
    Source = MySQL.Database("localhost", "cinescope", [ReturnSingleDatabase=true]),
    View   = Source{[Schema="cinescope", Item="vw_pbi_budget_vs_collection"]}[Data]
in
    View

// 4. vw_pbi_source_comparison
let
    Source = MySQL.Database("localhost", "cinescope", [ReturnSingleDatabase=true]),
    View   = Source{[Schema="cinescope", Item="vw_pbi_source_comparison"]}[Data]
in
    View
