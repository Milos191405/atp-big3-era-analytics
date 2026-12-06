-- ============================================================================
-- Database: atp_big_3
-- Step 4: Fact Table (fact_player_match) & Head-to-Head View (vw_head_to_head)
--   - fact_player_match: 2 rows per match (winner + loser), 1998-2024
--   - vw_head_to_head: 1 row per match, optimized for H2H dashboard page
-- ============================================================================

drop table if exists fact_player_match cascade;

create table fact_player_match as
select
    *,
    round(
        ((first_won + second_won + break_converted) * 1.0 / nullif(svpt, 0))::numeric,
        4
    ) as efficiency_score
from vw_player_matches;

-- indexes for performance
create index idx_fpm_match_id on fact_player_match (match_id);

create index idx_fpm_player_id on fact_player_match (player_id);

create index idx_fpm_player_name on fact_player_match (player_name);

create index idx_fpm_tourney_id on fact_player_match (tourney_id);

create index idx_fpm_tourney_date on fact_player_match (tourney_date);

create index idx_fpm_season_year on fact_player_match (season_year);

create index idx_fpm_surface on fact_player_match (surface);

create index idx_fpm_result on fact_player_match (result);

-- head-to-head view (1 row per match)
-- used for H2H dashboard page

drop view if exists vw_head_to_head;

create view vw_head_to_head as
select
    concat(tourney_id, '_', match_num)::text as match_id,
    tourney_id,
    tourney_name,
    tourney_level,
    tourney_date,
    season_year,
    surface,
    round,
    best_of,
    minutes,
    num_sets,

-- player A = winner
winner_id as player_a_id,
winner_name as player_a_name,
winner_ioc as player_a_country,
winner_rank as player_a_rank,

-- player B = loser
loser_id as player_b_id,
loser_name as player_b_name,
loser_ioc as player_b_country,
loser_rank as player_b_rank,
score,

-- match flags
case
    when winner_rank is not null
    and loser_rank is not null
    and winner_rank > loser_rank then true
    else false
end as is_upset,
case
    when best_of = 3
    and num_sets = 2 then true
    when best_of = 5
    and num_sets = 3 then true
    else false
end as is_straight_sets,

-- serve stats: player A (winner)
w_ace as player_a_ace,
w_df as player_a_df,
w_svpt as player_a_svpt,
w_1stIn as player_a_first_in,
w_1stWon as player_a_first_won,
w_2ndWon as player_a_second_won,
w_bpFaced as player_a_bp_faced,
w_bpSaved as player_a_bp_saved,
(l_bpFaced - l_bpSaved) as player_a_bp_converted,
l_bpFaced as player_a_bp_chances,

-- serve stats: player B (loser)
l_ace as player_b_ace,
l_df as player_b_df,
l_svpt as player_b_svpt,
l_1stIn as player_b_first_in,
l_1stWon as player_b_first_won,
l_2ndWon as player_b_second_won,
l_bpFaced as player_b_bp_faced,
l_bpSaved as player_b_bp_saved,
(w_bpFaced - w_bpSaved) as player_b_bp_converted,
w_bpFaced as player_b_bp_chances,

-- serve percentages: player A

case when w_svpt > 0
        then round((w_1stIn * 1.0 / w_svpt)::numeric, 4)
    end as player_a_first_serve_pct,

    case when w_1stIn > 0
        then round((w_1stWon * 1.0 / w_1stIn)::numeric, 4)
    end as player_a_first_serve_win_pct,

    case when (w_svpt - w_1stIn) > 0
        then round((w_2ndWon * 1.0 / (w_svpt - w_1stIn))::numeric, 4)
    end as player_a_second_serve_win_pct,

    case when w_svpt > 0
        then round(((w_1stWon + w_2ndWon) * 1.0 / w_svpt)::numeric, 4)
    end as player_a_total_serve_win_pct,

    case when w_bpFaced > 0
        then round((w_bpSaved * 1.0 / w_bpFaced)::numeric, 4)
    end as player_a_break_save_pct,

    case when l_bpFaced > 0
        then round(((l_bpFaced - l_bpSaved) * 1.0 / l_bpFaced)::numeric, 4)
    end as player_a_break_conversion_pct,

-- serve percentages: player B

case when l_svpt > 0
        then round((l_1stIn * 1.0 / l_svpt)::numeric, 4)
    end as player_b_first_serve_pct,

    case when l_1stIn > 0
        then round((l_1stWon * 1.0 / l_1stIn)::numeric, 4)
    end as player_b_first_serve_win_pct,

    case when (l_svpt - l_1stIn) > 0
        then round((l_2ndWon * 1.0 / (l_svpt - l_1stIn))::numeric, 4)
    end as player_b_second_serve_win_pct,

    case when l_svpt > 0
        then round(((l_1stWon + l_2ndWon) * 1.0 / l_svpt)::numeric, 4)
    end as player_b_total_serve_win_pct,

    case when l_bpFaced > 0
        then round((l_bpSaved * 1.0 / l_bpFaced)::numeric, 4)
    end as player_b_break_save_pct,

    case when w_bpFaced > 0
        then round(((w_bpFaced - w_bpSaved) * 1.0 / w_bpFaced)::numeric, 4)
    end as player_b_break_conversion_pct

from matches_clean;

-- validation

select
    count(*) as total_rows,
    count(*) / 2 as total_matches,
    count(*) filter (
        where
            result = 'win'
    ) as wins,
    count(*) filter (
        where
            result = 'loss'
    ) as losses,
    count(*) filter (
        where
            is_upset = true
            and result = 'win'
    ) as upsets,
    count(*) filter (
        where
            is_straight_sets = true
            and result = 'win'
    ) as straight_set_wins,
    count(distinct player_id) as unique_players,
    count(distinct tourney_id) as unique_tournaments,
    count(distinct season_year) as total_seasons
from fact_player_match;