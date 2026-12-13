# Phase 3: Business Intelligence & Executive Dashboard (Power BI)

This phase transforms the `atp_big_3` PostgreSQL Star Schema (**71,447 matches · 27 seasons · 1998–2024**) into a 5-page, dark-mode **Power BI Project (PBIP)** designed for executive tour monitoring, player diagnostics, head-to-head rivalries, and **Big 3 Era** career analytics (Djokovic, Nadal, Federer).

---

## Dashboard Pages

### 1. Season Overview
High-level executive view of the ATP Tour (`1998–2024`) with `Tournament level` and `Surface` slicers:
- **KPI Cards:** Total Matches, Upset Rate, Average Match Duration, and Straight Sets %.
- **Avg Match Duration — Top 10 Tournaments:** Horizontal bar chart highlighting the most physically demanding events.
- **Matches by Surface:** Donut chart breaking down tour volume across Hard, Clay, Grass, and Carpet.
- **Top Title Winners:** Table ranking the era's leading champions.
- **Upset Rate by Tournament Level:** Comparison of upset frequency across Grand Slams, Masters 1000, Olympics, ATP Finals, and ATP 250/500.

### 2. Player Performance
Deep-dive individual player analytics with `Player`, `Tournament level`, `Surface`, and `Round` slicers:
- **KPI Cards:** Win Rate, 1st Serve In %, 1st Serve Points Won %, and Break Point Save %.
- **Win Rate by Surface:** Surface-specific win percentage breakdown.
- **Player vs Tour Avg:** Clustered column comparison against ATP Tour averages across 4 core serve and pressure metrics (`1st serve in %`, `1st serve won %`, `Break save %`, `Break convert %`).
- **Grand Slam Results:** Structured tournament-by-tournament breakdown with color-coded surfaces and W-L records.
- **Rank Progression:** Line chart tracking ATP ranking movement.

### 3. Head to Head
Interactive player-vs-player comparison with `Player 1`, `Player 2`, `Tournament level`, and `Surface` slicers:
- **Hero Matchup Banner:** Displays both players' names, nationalities, last H2H rankings, and live H2H record (`1998–2024`), framed with color-coded player accents (`#378ADD` vs `#D85A30`).
- **Stat Comparison (Tornado Chart):** Side-by-side comparison of Player 1 vs Player 2 across `1st serve in %`, `1st serve won %`, `Break save %`, and `Break convert %` calculated exclusively from their mutual matches.
- **Mutual Matches (1998–2024):** Full match history table showing `Tournament`, `Surface` (color-coded), `Round`, `Winner` (color-coded), and `Score`.
- **H2H Win Rate by Surface:** 100% stacked bar chart breaking down mutual wins across surfaces.

### 4. Big 3 Era
Dedicated career rivalry overview comparing **Novak Djokovic** (`#10B981`), **Rafael Nadal** (`#EF9F27`), and **Roger Federer** (`#378ADD`) across `1998–2024` with `Season`, `Tournament level`, and `Surface` slicers:
- **3 Dynamic Career Banner Cards:** Live W–L record, Win %, and Grand Slam count for each player.
- **5 Individual Stat Cards (`D | N | F`):** Full-width comparison strip for `1st Serve In %`, `1st Serve Won %`, `2nd Serve Won %`, `Break Points Saved %`, and `Break Points Converted %`.
- **Cumulative Grand Slam Race (1998–2024):** 3-line trajectory tracking the historic Grand Slam title race.
- **Big 3 Win Rate by Surface:** Clustered column chart comparing Hard, Clay, Grass, and Carpet dominance.
- **Annual Win Rate Trajectory (1998–2024):** Season-by-season dominance curves.
- **Big 3 Career Comparison Table:** Matches, Wins, Win %, Titles, Grand Slams, Masters 1000, Dominance Ratio, and Clutch Index.

### 5. Big 3 Stats
3-column side-by-side career diagnostics layout (**Novak Djokovic** | **Rafael Nadal** | **Roger Federer**) with shared `Season`, `Tournament level`, and `Surface` slicers:
- **Per-Player Career Banner + 3 Mini KPI Cards:** `1st Serve %`, `1st Won %`, and `BP Saved %`.
- **Serve & Break vs. Tour Avg:** Side-by-side benchmark column charts for all three players against the ATP Tour average.
- **ATP Rank Progression (1998–2024):** Inverted-axis career ranking curves showing years spent at World #1.

---

## Dashboard Screenshots

### 1. Season Overview
![Season Overview](./screenshots/01_season_overview.png)

### 2. Player Performance
![Player Performance](./screenshots/02_player_performance.png)

### 3. Head to Head
![Head to Head](./screenshots/03_head_to_head.jpg)

### 4. Big 3 Era
![Big 3 Era](./screenshots/04_big3_era.jpg)

### 5. Big 3 Stats
![Big 3 Stats](./screenshots/05_big3_stats.jpg)

---

## Semantic Model & DAX Architecture

Stored in **PBIP (Power BI Project)** format using **TMDL** (Tabular Model Definition Language) and **PBIR** (Enhanced Report Format) for clean Git version control.

### Tables & Relationships
- **`fact_player_match`** (`142,894` rows) — Central fact table (2 rows per match: player & opponent perspective).
- **`dim_player`** (`1,722` rows), **`dim_tournament`** (`1,792` rows), **`dim_date`** (`9,808` days) — Star Schema dimension tables connected via single-direction many-to-one relationships.
- **`vw_head_to_head`** (`71,447` rows) — Match-level view linked via `match_id`, used to pull official set-by-set `score` values via `RELATED()`.
- **`Player2`** — Disconnected calculated table enabling independent Player 2 selection on the Head to Head page.
- **`Serve_Labels`** — Disconnected parameter table powering both *Player vs Tour Avg* and *H2H Stat Comparison* visuals.

### Key DAX Patterns
- **Cumulative Grand Slam Race:** Running total across `ALL('dim_date'[year])` up to `MAX('dim_date'[year])`.
- **Tour Benchmarks:** `CALCULATE(..., ALL(dim_player))` to compare any selected player against the full ATP Tour baseline while respecting surface and tournament filters.
- **Symmetric Head-to-Head Filtering:** Uses `REMOVEFILTERS(dim_player)` combined with explicit `player_id` and `opponent_id` predicates.
- **Dynamic Big 3 Cards:** Formatted career & serve summary measures responding live to all slicers.

---

## Visual Design System

Styled with a custom JSON theme ([atp_dark_theme.json](./atp_dark_theme.json)):
- **Canvas / Card Background:** `#0F1117` / `#161A24` with `#2A2D3A` borders (`6px` radius).
- **Big 3 Signature Colors:** Djokovic `#10B981` (Emerald), Nadal `#EF9F27` (Clay Orange), Federer `#378ADD` (Hard Blue).
- **Typography:** `Segoe UI` with consistent `20px` outer margins across all 5 pages (`1280 × 720`).

---

## Folder Structure

```text
powerbi/
├── ATP Big 3.pbip                  # Power BI Project entry point (open in Power BI Desktop)
├── ATP Big 3.Report/               # PBIR report definition (5 pages, visuals, custom theme)
├── ATP Big 3.SemanticModel/        # TMDL semantic model (tables, relationships, DAX measures)
├── atp_dark_theme.json             # Custom dark-mode Power BI theme
└── README.md                       # Phase 3 documentation
```

## How to Open
1. Ensure PostgreSQL is running with the **`atp_big_3`** database populated via [Phase 2 (SQL)](../sql/README.MD).
2. Open **`ATP Big 3.pbip`** in **Power BI Desktop** (latest version with PBIP/PBIR support enabled).
3. Click **Refresh** to load the latest data from `atp_big_3`.
