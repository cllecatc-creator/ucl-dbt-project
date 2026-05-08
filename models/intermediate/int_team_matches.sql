WITH int_matches AS 
(
    SELECT
    match_date,
    match_time,
    match_round,
    match_week,
    home_team,
    away_team,
    home_goals,
    away_goals,
    venue
    FROM {{ ref('stg_ucl_matches') }}

), home_team_view AS 
(
    SELECT
       match_date,
       CONCAT(
         CAST(match_date AS STRING), '_',
         LEAST(home_team, away_team), '_',
         GREATEST(home_team, away_team)
         ) AS match_id,
       home_team AS team,
       away_team AS opponent,
       TRUE AS is_home,
       venue AS match_venue,
       home_goals AS goals_for,
       away_goals AS goals_against,
       match_time,
       match_round,
       match_week
    FROM int_matches

), away_team_view AS 
(
    SELECT 
       match_date,
       CONCAT(
         CAST(match_date AS STRING), '_',
         LEAST(home_team, away_team), '_',
         GREATEST(home_team, away_team)
         ) AS match_id,
       away_team AS team,
       home_team AS opponent,
       FALSE AS is_home,
       venue AS match_venue,
       away_goals AS goals_for,
       home_goals AS goals_against,
       match_time,
       match_round,
       match_week
    FROM int_matches

), unioned_matches AS 
(
    SELECT * FROM home_team_view
    UNION ALL
    SELECT * FROM away_team_view

), team_cleaning AS 
(
    SELECT 
       match_date,
       match_id,
       match_time,
       match_round,
       match_week,
       team,
       opponent,
       is_home,
       match_venue,
       goals_for,
       goals_against,
    CASE 
      WHEN team LIKE '%Paris Saint-Germain%' THEN 'PSG'
      WHEN team LIKE '%Bayern Munich%' THEN 'Bayern Munich'
      WHEN team LIKE '%Arsenal%' THEN 'Arsenal'
      WHEN team LIKE '%Atlético Madrid%' THEN 'Atlético Madrid'
      ELSE team
      END AS team_clean
    FROM unioned_matches

), final_matches AS 
(
    SELECT
       match_date,
       match_id,
       team_clean AS team,
       opponent,
       is_home,
       match_venue,
       goals_for,
       goals_against,
       match_time,
       match_round,
       match_week,
    CASE 
      WHEN goals_for > goals_against THEN 'WIN'
      WHEN goals_for < goals_against THEN 'LOSS'
      ELSE 'DRAW'
    END AS result
    FROM team_cleaning
        
)
SELECT 
    match_date,
    match_id,
    team,
    opponent,
    is_home,
    match_venue,
    goals_for,
    goals_against,
    match_time,
    match_round,
    match_week,
    result
FROM final_matches