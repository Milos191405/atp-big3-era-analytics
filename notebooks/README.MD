# Phase 1: Python Multi-Season ETL & Exploratory Data Analysis (1998–2024)

This phase provides the complete data cleaning pipeline and exploratory analysis across **27 ATP Tour seasons (1998–2024)** — covering the entire **Big 3 era** (Novak Djokovic, Rafael Nadal, Roger Federer) and the modern tour.

---

## Notebooks Overview

| Notebook | Purpose | Output |
| :--- | :--- | :--- |
| **`01_raw_eda_cleaning.ipynb`** | Multi-season ingestion (`START_YEAR = 1998`, `END_YEAR = 2024`), anomaly detection, standardization, and validation | `../data/clean/atp_matches_1998_2024_clean.csv` (`71,447` clean matches) |
| **`02_eda_analysis.ipynb`** | 27-year trend analysis across surfaces, durations, tie-breaks, upsets, 0–2 comebacks, and a **Big 3 Era Deep Dive** | Embedded summary tables & Matplotlib charts |

---

## 1. Multi-Season Cleaning Pipeline (`01_raw_eda_cleaning.ipynb`)

- **Configurable Season Range:** Loads all `atp_matches_YYYY.csv` files between `START_YEAR` (`1998`) and `END_YEAR` (`2024`) — `81,831` raw matches — and tags each record with `season_year` (derived from the season file so late-December season-openers stay in their proper ATP season). Extending to `2025–2026` only requires adding the CSVs and updating `END_YEAR`.
- **Olympic Games Standardization:** Raw data labels 2000–2021 Olympic Games as `'A'` and only Paris 2024 as `'O'`. All Olympic matches (`440` clean) are standardized to `tourney_level = 'O'`.
- **Tournament Name Normalization:** Fixes historical casing splits (`Us Open` → `US Open`, `Rio De Janeiro` → `Rio de Janeiro`) so SQL and Power BI group tournaments cleanly.
- **Non-Standard Competitions Removed:** Filters out Davis Cup, Laver Cup, and Next Gen Finals.
- **Data Quality Filtering:** Removes missing/empty scores, unfinished matches (`RET`, `W/O`, `DEF`, `ABD`, `Walkover`, `Default`, `Unfinished`), and invalid set structures.
- **Duration Dataset Separation (`df_duration`):** Retains Roland Garros and Olympic Games in `df_clean` for all non-duration analytics while excluding rows with missing `minutes` only in duration analyses. *(Across 1998–2024, Roland Garros has `92.7%` duration coverage — missing mainly 2022 and 2024.)*

### Validation Summary (`atp_matches_1998_2024_clean.csv`)
- **81,831** raw → **71,447** clean completed ATP matches
- **0** unfinished matches, **0** invalid sets, **0** missing scores, **0** missing surfaces, **0** duplicate `(tourney_id, match_num)` keys
- **Surfaces:** Hard (`38,470`), Clay (`23,113`), Grass (`7,834`), Carpet (`2,030`)

---

## 2. Exploratory Data Analysis (`02_eda_analysis.ipynb`)

1. **Tournament & Surface Evolution (1998–2024):** Category breakdown (`A`, `M`, `G`, `O`, `F`), stacked area chart showing Hard court growth and Carpet's retirement after 2009, and Top 10 tournaments.
2. **Match Duration Trends:** BO3 vs. BO5 duration stats by surface and a 27-year median BO3 duration trend chart.
3. **Tie-Break Analysis:** Tie-break rates by surface, annual trend (1998–2024), and Top 10 tie-break-heavy tournaments (min. 300 matches).
4. **Ranking Upsets & Grand Slam Comebacks:** Favorite win rate by tournament level and **532** BO5 `0–2 → 3–2` comebacks (`4.04%` of BO5 matches), including Top 10 comeback leaders and Big 3 comebacks.
5. **Big 3 Era Deep Dive:** Career win/loss & major title comparison, annual win-rate trajectory (1998–2024), surface win rates, and the **145-match** Big 3 Head-to-Head matrix.

---

## Data Source
Historical ATP match data (`1998–2024`) originates from **Jeff Sackmann's** open-source datasets ([Tennis Abstract](https://www.tennisabstract.com) / [@JeffSackmann](https://github.com/JeffSackmann)). Future `2025–2026` seasons can be appended via [TML-Database](https://github.com/Tennismylife/TML-Database).
