-- ============================================================================
-- Database: atp_big_3
-- Step 5: Analytical SQL Queries — ATP Big 3 Era (1998-2024)
-- Notes:
--   - fact_player_match has 2 rows per match (winner + loser).
--   - Use result = 'win' (or COUNT(*)/2) for match-level aggregations.
--   - Match-level score & H2H details live in vw_head_to_head.
-- ============================================================================


-- 1. Surface analysis (1998-2024)
SELECT
    surface,
    COUNT(*) FILTER (WHERE result = 'win') AS total_matches,
    ROUND(AVG(minutes) FILTER (WHERE result = 'win' AND minutes IS NOT NULL)::numeric, 1) AS avg_duration_min,
    ROUND(
        COUNT(*) FILTER (WHERE is_straight_sets AND result = 'win') * 100.0
        / NULLIF(COUNT(*) FILTER (WHERE result = 'win'), 0), 1
    ) AS straight_sets_pct,
    ROUND(
        COUNT(*) FILTER (WHERE is_upset AND result = 'win') * 100.0
        / NULLIF(COUNT(*) FILTER (WHERE result = 'win'), 0), 1
    ) AS upset_rate_pct
FROM fact_player_match
GROUP BY surface
ORDER BY total_matches DESC;


-- 2. Era win-rate leaders (min. 200 matches)
SELECT
    f.player_name,
    f.player_country,
    p.is_big_3,
    COUNT(*) AS matches_played,
    COUNT(*) FILTER (WHERE f.result = 'win') AS wins,
    ROUND(AVG(CASE WHEN f.result = 'win' THEN 1.0 ELSE 0.0 END) * 100, 1) AS win_rate_pct,
    ROUND(AVG(f.dominance_ratio), 2) AS avg_dominance_ratio,
    ROUND(AVG(f.clutch_index), 2) AS avg_clutch_index,
    RANK() OVER (
        ORDER BY AVG(CASE WHEN f.result = 'win' THEN 1.0 ELSE 0.0 END) DESC
    ) AS win_rate_rank
FROM fact_player_match f
JOIN dim_player p ON f.player_id = p.player_id
GROUP BY f.player_name, f.player_country, p.is_big_3
HAVING COUNT(*) >= 200
ORDER BY win_rate_rank
LIMIT 20;


-- 3. Serve & break-point stats by match outcome
SELECT
    result,
    COUNT(*) AS player_matches,
    ROUND(AVG(first_serve_pct) * 100, 1) AS avg_first_serve_pct,
    ROUND(AVG(first_serve_win_pct) * 100, 1) AS avg_first_serve_win_pct,
    ROUND(AVG(second_serve_win_pct) * 100, 1) AS avg_second_serve_win_pct,
    ROUND(AVG(total_serve_win_pct) * 100, 1) AS avg_total_serve_win_pct,
    ROUND(AVG(break_conversion_pct) * 100, 1) AS avg_break_conversion_pct,
    ROUND(AVG(break_save_pct) * 100, 1) AS avg_break_save_pct
FROM fact_player_match
WHERE svpt IS NOT NULL
GROUP BY result
ORDER BY result;


-- 4. Top servers of the era (winners only, min. 200 wins with serve stats)
SELECT
    player_name,
    COUNT(*) AS wins_with_stats,
    ROUND(AVG(first_serve_pct) * 100, 1) AS avg_first_serve_pct,
    ROUND(AVG(first_serve_win_pct) * 100, 1) AS avg_first_serve_win_pct,
    ROUND(AVG(second_serve_win_pct) * 100, 1) AS avg_second_serve_win_pct,
    ROUND(AVG(total_serve_win_pct) * 100, 1) AS avg_total_serve_win_pct,
    ROUND(AVG(ace)::numeric, 1) AS avg_aces,
    ROUND(AVG(df)::numeric, 1) AS avg_double_faults
FROM fact_player_match
WHERE result = 'win'
  AND svpt IS NOT NULL
GROUP BY player_name
HAVING COUNT(*) >= 200
ORDER BY avg_total_serve_win_pct DESC
LIMIT 20;


-- 5. Upset rate by tournament level (including standardized Olympics)
SELECT
    t.tourney_level,
    t.tourney_level_name,
    COUNT(*) FILTER (WHERE f.result = 'win') AS total_matches,
    COUNT(*) FILTER (WHERE f.is_upset AND f.result = 'win') AS upsets,
    ROUND(
        COUNT(*) FILTER (WHERE f.is_upset AND f.result = 'win') * 100.0
        / NULLIF(COUNT(*) FILTER (WHERE f.result = 'win'), 0), 1
    ) AS upset_rate_pct
FROM fact_player_match f
JOIN dim_tournament t ON f.tourney_id = t.tourney_id
WHERE f.player_rank IS NOT NULL
  AND f.opponent_rank IS NOT NULL
GROUP BY t.tourney_level, t.tourney_level_name
ORDER BY upset_rate_pct DESC;


-- 6. Season-by-season tour evolution (1998-2024) with YoY duration delta
WITH seasonal AS (
    SELECT
        season_year,
        COUNT(*) FILTER (WHERE result = 'win') AS total_matches,
        ROUND(AVG(minutes) FILTER (WHERE result = 'win' AND best_of = 3 AND minutes IS NOT NULL)::numeric, 1) AS avg_bo3_min,
        ROUND(
            COUNT(*) FILTER (WHERE is_upset AND result = 'win') * 100.0
            / NULLIF(COUNT(*) FILTER (WHERE result = 'win'), 0), 1
        ) AS upset_rate_pct
    FROM fact_player_match
    GROUP BY season_year
)
SELECT
    season_year,
    total_matches,
    avg_bo3_min,
    ROUND(avg_bo3_min - LAG(avg_bo3_min) OVER (ORDER BY season_year), 1) AS yoy_bo3_min_delta,
    upset_rate_pct
FROM seasonal
ORDER BY season_year;


-- 7. Big 3 career overview & major titles (1998-2024 clean completed matches)
SELECT
    f.player_name,
    COUNT(*) AS total_matches,
    COUNT(*) FILTER (WHERE f.result = 'win') AS wins,
    COUNT(*) FILTER (WHERE f.result = 'loss') AS losses,
    ROUND(AVG(CASE WHEN f.result = 'win' THEN 1.0 ELSE 0.0 END) * 100, 1) AS win_rate_pct,
    COUNT(*) FILTER (WHERE f.result = 'win' AND f.round = 'F') AS total_titles,
    COUNT(*) FILTER (WHERE f.result = 'win' AND f.round = 'F' AND f.tourney_level = 'G') AS grand_slams,
    COUNT(*) FILTER (WHERE f.result = 'win' AND f.round = 'F' AND f.tourney_level = 'M') AS masters_1000,
    COUNT(*) FILTER (WHERE f.result = 'win' AND f.round = 'F' AND f.tourney_level = 'F') AS atp_finals,
    COUNT(*) FILTER (WHERE f.result = 'win' AND f.round = 'F' AND f.tourney_level = 'O') AS olympic_golds,
    ROUND(AVG(f.dominance_ratio), 2) AS avg_dominance_ratio,
    ROUND(AVG(f.clutch_index), 2) AS avg_clutch_index,
    ROUND(AVG(f.efficiency_score) * 100, 1) AS avg_efficiency_pct
FROM fact_player_match f
JOIN dim_player p ON f.player_id = p.player_id
WHERE p.is_big_3 = TRUE
GROUP BY f.player_name
ORDER BY grand_slams DESC, win_rate_pct DESC;


-- 8. Big 3 performance by surface
SELECT
    f.player_name,
    f.surface,
    COUNT(*) AS matches,
    COUNT(*) FILTER (WHERE f.result = 'win') AS wins,
    ROUND(AVG(CASE WHEN f.result = 'win' THEN 1.0 ELSE 0.0 END) * 100, 1) AS win_rate_pct,
    COUNT(*) FILTER (WHERE f.result = 'win' AND f.round = 'F') AS titles,
    ROUND(AVG(f.dominance_ratio), 2) AS avg_dominance_ratio
FROM fact_player_match f
JOIN dim_player p ON f.player_id = p.player_id
WHERE p.is_big_3 = TRUE
GROUP BY f.player_name, f.surface
ORDER BY f.player_name, win_rate_pct DESC;


-- 9. Big 3 annual trajectory with cumulative Grand Slam titles
WITH annual_big3 AS (
    SELECT
        f.player_name,
        f.season_year,
        COUNT(*) AS matches,
        COUNT(*) FILTER (WHERE f.result = 'win') AS wins,
        ROUND(AVG(CASE WHEN f.result = 'win' THEN 1.0 ELSE 0.0 END) * 100, 1) AS win_rate_pct,
        COUNT(*) FILTER (WHERE f.result = 'win' AND f.round = 'F' AND f.tourney_level = 'G') AS gs_titles
    FROM fact_player_match f
    JOIN dim_player p ON f.player_id = p.player_id
    WHERE p.is_big_3 = TRUE
    GROUP BY f.player_name, f.season_year
)
SELECT
    player_name,
    season_year,
    matches,
    wins,
    win_rate_pct,
    gs_titles,
    SUM(gs_titles) OVER (
        PARTITION BY player_name
        ORDER BY season_year
    ) AS cumulative_gs_titles
FROM annual_big3
ORDER BY player_name, season_year;


-- 10. Big 3 Head-to-Head breakdown (overall & by surface)
SELECT
    LEAST(player_a_name, player_b_name) AS player_1,
    GREATEST(player_a_name, player_b_name) AS player_2,
    surface,
    COUNT(*) AS h2h_matches,
    COUNT(*) FILTER (WHERE player_a_name = LEAST(player_a_name, player_b_name)) AS player_1_wins,
    COUNT(*) FILTER (WHERE player_a_name = GREATEST(player_a_name, player_b_name)) AS player_2_wins
FROM vw_head_to_head
WHERE player_a_name IN ('Novak Djokovic', 'Rafael Nadal', 'Roger Federer')
  AND player_b_name IN ('Novak Djokovic', 'Rafael Nadal', 'Roger Federer')
GROUP BY 1, 2, 3
ORDER BY 1, 2, h2h_matches DESC;
