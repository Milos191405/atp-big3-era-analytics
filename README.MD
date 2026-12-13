# ATP Big 3 Era Analytics (1998–2024) — End-to-End Data Pipeline & BI Dashboard

An end-to-end sports analytics project covering **27 ATP Tour seasons (1998–2024)** — the complete **Big 3 era** (Novak Djokovic, Rafael Nadal, and Roger Federer) and the transition to the modern tour. Transforms **81,831 raw match records** into a validated **71,447-match** analytical dataset, a PostgreSQL Star Schema (`atp_big_3`, **142,894** player-match rows), and a dark-mode **Power BI (PBIP)** executive dashboard.

---

## Dataset Highlights (1998–2024)

| Metric | Value |
| :--- | :--- |
| **Seasons Covered** | 27 ATP Seasons (`1998–2024`, extensible to `2025–2026`) |
| **Raw → Clean Matches** | `81,831` → `71,447` completed ATP matches (`142,894` player-match fact rows) |
| **Unique Players & Tournaments** | `1,722` unique players · `1,792` tournament editions |
| **Surfaces** | Hard (`38,470`) · Clay (`23,113`) · Grass (`7,834`) · Carpet (`2,030`, retired 2009) |
| **Big 3 Completed Matches** | Federer `1,184W–267L` (`81.6%`) · Djokovic `1,055W–200L` (`84.1%`) · Nadal `1,026W–216L` (`82.6%`) |
| **Big 3 Head-to-Head Classics** | `145` completed H2H matches (Djokovic–Nadal `31–26`, Djokovic–Federer `27–21`, Nadal–Federer `24–16`) |

---

## Tech Stack

| Layer | Technologies |
| :--- | :--- |
| **Data Engineering & EDA** | Python, Pandas, NumPy, Matplotlib, Jupyter Notebook |
| **Data Modeling & Analytics** | PostgreSQL (`atp_big_3`), SQL (Star Schema, Views, Indexing, Window Functions) |
| **Business Intelligence** | Power BI Desktop (PBIP / TMDL / PBIR), DAX, Custom Dark JSON Theme |

---

## End-to-End Architecture

```text
Multi-Season Raw ATP CSVs (1998–2024, 27 files)
        │
        ▼
Phase 1: Python ETL & EDA  (notebooks/)
  • Configurable season range (START_YEAR / END_YEAR) + season_year column
  • Anomaly filtering (RET, W/O, DEF, ABD, invalid sets, non-standard exhibitions)
  • Standardization: Olympic Games → 'O' (2000–2024), tournament name casing fixes
  • Output → data/clean/atp_matches_1998_2024_clean.csv (71,447 clean matches)
        │
        ▼
Phase 2: PostgreSQL Star Schema  (sql/ → database: atp_big_3)
  • 1:1 player ID/name normalization for Power BI referential integrity
  • Dual-perspective view (vw_player_matches) & match-level H2H view (vw_head_to_head)
  • Physical Star Schema: fact_player_match (142,894 rows) + dim_player, dim_tournament, dim_date
  • Custom KPIs: Dominance Ratio, Clutch Index, Efficiency Score, is_big_3 flag
        │
        ▼
Phase 3: Power BI Executive Dashboard  (powerbi/)
  • Interactive PBIP report (TMDL + PBIR) with custom dark theme
  • Season Overview, Player Performance, and Head-to-Head analytics
```

---

## Project Phases & Documentation

Each phase has its own dedicated technical README:

### 1. [Python — Multi-Season Cleaning & Exploratory Analysis](./notebooks/README.MD)
- Loads and unifies 27 ATP seasons (`1998–2024`) with a configurable `START_YEAR`/`END_YEAR` pipeline designed for seamless extension to `2025–2026`.
- Filters unfinished matches (`RET`, `W/O`, `DEF`, `ABD`, etc.), invalid set structures, and non-standard competitions (Davis Cup, Laver Cup, Next Gen Finals).
- Standardizes Olympic Games tournament level to `'O'` across 2000–2024 and fixes historical tournament casing inconsistencies (`Us Open` → `US Open`, `Rio De Janeiro` → `Rio de Janeiro`).
- Explores 27-year surface evolution (including Carpet retirement), match duration trends, tie-break rates, `532` Grand Slam 0–2 → 3–2 comebacks, and a full **Big 3 Deep Dive**.

### 2. [PostgreSQL — Star Schema & Advanced SQL Analytics](./sql/README.MD)
- Builds the `atp_big_3` Star Schema centered on `fact_player_match` (`142,894` rows — 2 rows per match) linked to `dim_player` (`1,722` players with `is_big_3`, `first_season`, `last_season`), `dim_tournament` (`1,792` editions including `Olympics`), and `dim_date` (`9,808` calendar days, `1998–2024`).
- Normalizes player ID/name edge cases to enforce strict `UNIQUE` keys for Power BI relationships.
- Engineers advanced tennis KPIs (`dominance_ratio`, `clutch_index`, `efficiency_score`, `break_save_pct`, `break_conversion_pct`) and a match-level `vw_head_to_head` view.
- Full schema and formula reference available in the [SQL Data Dictionary](./sql/data_dictionary.md).

### 3. [Power BI — Interactive Executive Dashboard](./powerbi/README.md)
- **Page 1 — Season Overview:** Tour-level KPIs (Total Matches, Upset Rate, Avg Match Duration, Straight Sets %), top longest tournaments, surface distribution, top title winners, and upset rate by tournament level.
- **Page 2 — Player Performance:** Individual player KPIs, win rate by surface, Player vs. ATP Tour Average serve/break benchmarks, Grand Slam tournament results, and ATP rank progression.
- **Page 3 — Head to Head:** Interactive 2-player matchup banner with live `1998–2024` H2H record, Tornado Chart comparing 4 serve/pressure metrics in mutual matches, full mutual match history with set scores, and H2H win rate by surface.
- **Page 4 — Big 3 Era:** Career rivalry showcase for Djokovic (`#10B981`), Nadal (`#EF9F27`), and Federer (`#378ADD`) with 3 dynamic career banners, 5 individual serve/break stat cards, Cumulative Grand Slam Race, Win Rate by Surface, Annual Win Rate Trajectory, and Career Comparison table.
- **Page 5 — Big 3 Stats:** 3-column side-by-side career diagnostics layout (`Djokovic | Nadal | Federer`) comparing `1st Serve %`, `1st Won %`, `BP Saved %`, Serve & Break vs. Tour Avg benchmarks, and inverted-axis Career ATP Rank Progression (`1998–2024`).

---

## Dashboard Preview

### 1. Season Overview (1998–2024)
![Season Overview](./powerbi/screenshots/01_season_overview.png)

### 2. Player Performance
![Player Performance](./powerbi/screenshots/02_player_performance.png)

### 3. Head to Head
![Head to Head](./powerbi/screenshots/03_head_to_head.jpg)

### 4. Big 3 Era — Career Rivalry & Grand Slam Race
![Big 3 Era](./powerbi/screenshots/04_big3_era.jpg)

### 5. Big 3 Stats — Side-by-Side Serve, Break & Rank Diagnostics
![Big 3 Stats](./powerbi/screenshots/05_big3_stats.jpg)

---

## Repository Structure

```text
atp-big3-era-analytics/
├── data/
│   ├── raw/                  # Raw ATP CSV snapshots
│   └── clean/                # Cleaned multi-season dataset (atp_matches_1998_2024_clean.csv)
├── notebooks/                # Phase 1: Python multi-season ETL, EDA & notebooks/README.MD
├── exports/                  # Static HTML exports of Jupyter notebooks
├── sql/                      # Phase 2: PostgreSQL Star Schema scripts (atp_big_3) & Data Dictionary
├── powerbi/                  # Phase 3: PBIP project (TMDL + PBIR), dark theme & powerbi/README.md
├── tennis_atp/               # Local archive of historical ATP match datasets (1968–2024)
└── README.MD                 # Project overview
```

---

## Roadmap
- [x] Phase 1: Multi-season Python ETL & Big 3 Era EDA (`1998–2024`)
- [x] Phase 2: PostgreSQL `atp_big_3` Star Schema (`fact_player_match`, dimensions, H2H view, indexes, 10 analytical queries)
- [x] Phase 3: 5-page Power BI PBIP (`ATP Big 3.pbip`) connected to `atp_big_3`, featuring **Big 3 Era** & **Big 3 Stats** pages
- [ ] Phase 4: Extend dataset with `2025–2026` seasons (TML-Database) to track Djokovic's ongoing career & the Alcaraz/Sinner era

---

## Data Source
Historical ATP match data (`1998–2024`) originates from **Jeff Sackmann's** open-source tennis datasets ([Tennis Abstract](https://www.tennisabstract.com) / [@JeffSackmann](https://github.com/JeffSackmann)). Planned `2025–2026` updates will incorporate community-maintained [TML-Database](https://github.com/Tennismylife/TML-Database) releases.
