# Phase 2: PostgreSQL Star Schema & Advanced Analytics (`atp_big_3`)

This stage transforms the cleaned multi-season ATP dataset (`atp_matches_1998_2024_clean.csv`, **71,447 matches** across **27 seasons**) into a PostgreSQL Star Schema (`atp_big_3`) optimized for Power BI and historical Big 3 era analytics.

---

## Data Architecture: The Star Schema

### 1. Fact Table: `fact_player_match` (`142,894` rows)
* **Granularity:** 2 rows per match (winner + loser perspective) across `1998–2024`.
* **Purpose:** Centralizes all match outcomes, `season_year`, serve/return/break-point stats, and engineered KPIs (`dominance_ratio`, `clutch_index`, `efficiency_score`, `is_upset`, `is_straight_sets`).
* **Head-to-Head View (`vw_head_to_head`):** 1 row per match (`71,447` rows) with `season_year` and full score strings for the Power BI H2H page.

### 2. Dimension Tables
* **`dim_player` (`1,722` rows):** Unique players with `UNIQUE` indexes on both `player_id` and `player_name`, plus `is_big_3`, `first_season`, `last_season`, and `is_active_2024`.
* **`dim_tournament` (`1,792` rows):** Unique tournament editions with `surface`, `season_year`, and standardized `tourney_level_name` (`Grand Slam`, `Masters 1000`, `ATP Finals`, `Olympics`, `ATP 250 / ATP 500`).
* **`dim_date` (`9,808` rows):** Full daily calendar spine (`1998-01-05` to `2024-11-11`) generated via `generate_series`.

---

## Advanced Metrics & Data Dictionary
**For detailed definitions of all tables, columns, and custom formulas, refer to the [Data Dictionary](./data_dictionary.md).**

---

## Performance Optimization and Data Quality
* **1:1 Player Normalization:** Resolves multi-season ID/name edge cases (`Martin Landaluce` dual ID, `Edouard Roger-Vasselin` hyphenation) in `01_cleaning.sql` so Power BI many-to-one relationships refresh cleanly.
* **Indexing:** B-Tree indexes on `match_id`, `player_id`, `player_name`, `tourney_id`, `tourney_date`, `season_year`, `surface`, and `result`, plus `UNIQUE` indexes on all dimension keys.
* **Numeric Precision:** Explicit `::numeric` casting with `NULLIF(..., 0)` guards to prevent division-by-zero and floating-point drift.

---

## Script Execution Order
1. `01_cleaning.sql` – Staging table creation (`atp_matches_raw_clean`), CSV load (`COPY` / `\copy`), player normalization, and `matches_clean` validation (`71,447` rows).
2. `02_views_player_match.sql` – Dual-perspective `vw_player_matches` view with `season_year` and serve/break/advanced KPIs.
3. `03_dimensions.sql` – Dimension tables (`dim_player`, `dim_tournament`, `dim_date`) with `UNIQUE` indexes.
4. `04_fact_tables.sql` – Physical `fact_player_match` table (`142,894` rows), B-Tree indexes, `vw_head_to_head` view, and full integrity validation.
5. `05_analysis.sql` – Analytical SQL queries and exploratory aggregations.