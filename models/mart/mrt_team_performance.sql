WITH team_matches AS 
(
    SELECT 
       team,
       goals_for,
       goals_against,
       result
    FROM {{ ref('int_team_matches') }}

), team_aggregated_performance AS 
( 
    SELECT 
       team,
       COUNT(*) AS matches_played,
       SUM(CASE WHEN result = 'WIN' THEN 1 ELSE 0 END) AS wins,
       SUM(CASE WHEN result = 'LOSS' THEN 1 ELSE 0 END) AS losses,
       SUM(CASE WHEN result = 'DRAW' THEN 1 ELSE 0 END) AS draws,
       SUM(goals_for) AS goals_for,
       SUM(goals_against) AS goals_against,
       SUM(goals_for) - SUM(goals_against) AS goal_diff
    FROM team_matches
    GROUP BY team

), semi_final_team AS 
(
    SELECT 
       team,
       matches_played,
       wins,
       losses,
       draws,
       goals_for,
       goals_against,
       goal_diff,
       ROUND(SAFE_DIVIDE(goals_for, matches_played),2) AS goals_per_match,
       ROUND(SAFE_DIVIDE(goals_against, matches_played),2) AS goals_conceded_per_match
    FROM team_aggregated_performance
    WHERE team IN ('Arsenal', 'PSG', 'Bayern Munich','Atletico Madrid')
)
SELECT
   team,
   matches_played,
   wins,
   losses,
   draws,
   goals_for,
   goals_against,
   goal_diff,
   goals_per_match,
   goals_conceded_per_match,
   ROUND(SAFE_DIVIDE(wins, matches_played),2) AS win_rate,
   RANK() OVER(
          ORDER BY SAFE_DIVIDE(wins, matches_played) DESC,
          goal_diff DESC
   ) AS team_rank
FROM semi_final_team