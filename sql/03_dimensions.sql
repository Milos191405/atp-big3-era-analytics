-- ============================================================================
-- Database: atp_big_3
-- Step 3: Star Schema Dimension Tables (1998-2024 Big 3 Era)
--   - dim_player: one row per unique player (1:1 with player_id & player_name)
--   - dim_tournament: one row per tournament edition with level categorization
--   - dim_date: full daily calendar spine from first to last match date
-- ============================================================================

-- 1. dim_player
DROP TABLE IF EXISTS dim_player CASCADE;

CREATE TABLE dim_player AS
WITH player_latest AS (
    SELECT DISTINCT ON (player_id)
        player_id,
        player_name,
        player_hand,
        player_country
    FROM vw_player_matches
    ORDER BY player_id, tourney_date DESC
),
player_span AS (
    SELECT
        player_id,
        MIN(season_year) AS first_season,
        MAX(season_year) AS last_season
    FROM vw_player_matches
    GROUP BY player_id
)
SELECT
    l.player_id,
    l.player_name,
    l.player_hand,
    l.player_country,
    (s.last_season = 2024) AS is_active_2024,
    (l.player_name IN ('Novak Djokovic', 'Rafael Nadal', 'Roger Federer')) AS is_big_3,
    s.first_season,
    s.last_season
FROM player_latest l
JOIN player_span s ON l.player_id = s.player_id;

CREATE UNIQUE INDEX idx_dim_player_id ON dim_player (player_id);
CREATE UNIQUE INDEX idx_dim_player_name ON dim_player (player_name);

-- 2. dim_tournament
DROP TABLE IF EXISTS dim_tournament CASCADE;

CREATE TABLE dim_tournament AS
SELECT DISTINCT
    tourney_id,
    tourney_name,
    surface,
    tourney_level,
    CASE tourney_level
        WHEN 'G' THEN 'Grand Slam'
        WHEN 'F' THEN 'ATP Finals'
        WHEN 'M' THEN 'Masters 1000'
        WHEN 'O' THEN 'Olympics'
        WHEN 'A' THEN 'ATP 250 / ATP 500'
        ELSE 'Other'
    END AS tourney_level_name,
    season_year
FROM matches_clean;

CREATE UNIQUE INDEX idx_dim_tournament_id ON dim_tournament (tourney_id);

-- 3. dim_date
DROP TABLE IF EXISTS dim_date CASCADE;

CREATE TABLE dim_date AS
SELECT
    d::date AS full_date,
    EXTRACT(YEAR FROM d)::int AS year,
    EXTRACT(MONTH FROM d)::int AS month,
    TRIM(TO_CHAR(d, 'Month')) AS month_name,
    TRIM(TO_CHAR(d, 'Mon')) AS month_short,
    EXTRACT(QUARTER FROM d)::int AS quarter,
    TO_CHAR(d, 'YYYY-MM') AS year_month,
    EXTRACT(DOW FROM d)::int AS day_of_week,
    TRIM(TO_CHAR(d, 'Day')) AS day_name,
    CASE
        WHEN EXTRACT(DOW FROM d) IN (0, 6) THEN TRUE
        ELSE FALSE
    END AS is_weekend
FROM generate_series(
    (SELECT MIN(tourney_date) FROM matches_clean),
    (SELECT MAX(tourney_date) FROM matches_clean),
    INTERVAL '1 day'
) d;

CREATE UNIQUE INDEX idx_dim_date_full_date ON dim_date (full_date);

-- 4. Validation
SELECT
    (SELECT COUNT(*) FROM dim_player) AS total_players,
    (SELECT COUNT(*) FROM dim_player WHERE is_big_3) AS big_3_count,
    (SELECT COUNT(*) FROM dim_tournament) AS total_tournament_editions,
    (SELECT COUNT(*) FROM dim_date) AS total_calendar_days,
    (SELECT MIN(full_date) FROM dim_date) AS min_date,
    (SELECT MAX(full_date) FROM dim_date) AS max_date;