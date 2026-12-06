-- ============================================================================
-- Database: atp_big_3
-- Step 1: Load multi-season cleaned CSV (1998-2024) and create matches_clean
-- ============================================================================

-- 1. Create staging table matching atp_matches_1998_2024_clean.csv (54 columns)
DROP TABLE IF EXISTS atp_matches_raw_clean CASCADE;

CREATE TABLE atp_matches_raw_clean (
    tourney_id varchar(50),
    tourney_name varchar(255),
    surface varchar(50),
    draw_size int,
    tourney_level varchar(10),
    tourney_date date,
    match_num int,
    winner_id int,
    winner_seed double precision,
    winner_entry varchar(50),
    winner_name varchar(255),
    winner_hand varchar(10),
    winner_ht double precision,
    winner_ioc varchar(10),
    winner_age double precision,
    loser_id int,
    loser_seed double precision,
    loser_entry varchar(50),
    loser_name varchar(255),
    loser_hand varchar(10),
    loser_ht double precision,
    loser_ioc varchar(10),
    loser_age double precision,
    score varchar(255),
    best_of int,
    round varchar(20),
    minutes double precision,
    w_ace double precision,
    w_df double precision,
    w_svpt double precision,
    w_1stin double precision,
    w_1stwon double precision,
    w_2ndwon double precision,
    w_svgms double precision,
    w_bpsaved double precision,
    w_bpfaced double precision,
    l_ace double precision,
    l_df double precision,
    l_svpt double precision,
    l_1stin double precision,
    l_1stwon double precision,
    l_2ndwon double precision,
    l_svgms double precision,
    l_bpsaved double precision,
    l_bpfaced double precision,
    winner_rank double precision,
    winner_rank_points double precision,
    loser_rank double precision,
    loser_rank_points double precision,
    season_year int,
    sets text,
    num_sets int,
    unfinished boolean,
    invalid_set boolean
);

-- 2. Load data from CSV
-- Server-side COPY requires a path readable by the PostgreSQL service (e.g. C:/Users/Public/).
-- When running via psql from the repo root, you can use client-side \copy instead:
--   \copy atp_matches_raw_clean FROM 'data/clean/atp_matches_1998_2024_clean.csv' WITH (FORMAT CSV, HEADER TRUE, DELIMITER ',', QUOTE '"', ESCAPE '"');
COPY atp_matches_raw_clean
FROM 'C:/Users/Public/atp_matches_1998_2024_clean.csv'
WITH (
    FORMAT CSV,
    HEADER TRUE,
    DELIMITER ',',
    QUOTE '"',
    ESCAPE '"'
);

-- 3. Create cleaned dataset with player ID/name normalization (ensures 1:1 uniqueness for Power BI)
DROP TABLE IF EXISTS matches_clean CASCADE;

CREATE TABLE matches_clean AS
SELECT
    tourney_id,
    tourney_name,
    surface,
    draw_size,
    tourney_level,
    tourney_date,
    match_num,
    CASE WHEN winner_id = 211776 THEN 212021 ELSE winner_id END AS winner_id,
    winner_seed,
    winner_entry,
    CASE WHEN winner_name = 'Edouard Roger Vasselin' THEN 'Edouard Roger-Vasselin' ELSE winner_name END AS winner_name,
    winner_hand,
    winner_ht,
    winner_ioc,
    winner_age,
    CASE WHEN loser_id = 211776 THEN 212021 ELSE loser_id END AS loser_id,
    loser_seed,
    loser_entry,
    CASE WHEN loser_name = 'Edouard Roger Vasselin' THEN 'Edouard Roger-Vasselin' ELSE loser_name END AS loser_name,
    loser_hand,
    loser_ht,
    loser_ioc,
    loser_age,
    score,
    best_of,
    round,
    minutes,
    w_ace,
    w_df,
    w_svpt,
    w_1stin,
    w_1stwon,
    w_2ndwon,
    w_svgms,
    w_bpsaved,
    w_bpfaced,
    l_ace,
    l_df,
    l_svpt,
    l_1stin,
    l_1stwon,
    l_2ndwon,
    l_svgms,
    l_bpsaved,
    l_bpfaced,
    winner_rank,
    winner_rank_points,
    loser_rank,
    loser_rank_points,
    season_year,
    sets,
    num_sets,
    unfinished,
    invalid_set
FROM atp_matches_raw_clean
WHERE
    score IS NOT NULL
    AND TRIM(score) <> ''
    AND score NOT LIKE '%RET%'
    AND score NOT LIKE '%W/O%'
    AND score NOT LIKE '%DEF%'
    AND score NOT LIKE '%ABD%'
    AND invalid_set = FALSE
    AND unfinished = FALSE;

-- 4. Validation
SELECT
    COUNT(*) AS total_matches,
    MIN(season_year) AS min_season,
    MAX(season_year) AS max_season,
    COUNT(DISTINCT season_year) AS total_seasons,
    COUNT(*) FILTER (WHERE minutes IS NULL) AS missing_minutes,
    COUNT(*) FILTER (WHERE score IS NULL) AS missing_scores,
    COUNT(DISTINCT tourney_id) AS total_tournament_editions,
    COUNT(DISTINCT winner_id) AS unique_winners
FROM matches_clean;