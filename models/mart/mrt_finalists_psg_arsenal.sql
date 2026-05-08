WITH base_team_matches AS 
(
    SELECT 
       match_date,
       team,
       result,
       goals_for,
       goals_against,
       CASE 
         WHEN result = 'WIN' THEN 3
         WHEN result = 'DRAW' THEN 1
         WHEN result = 'LOSS' THEN 0
       END AS points
    FROM {{ ref('int_team_matches') }}
    WHERE team IN ('PSG','Arsenal')

), team_cumulative_performance AS 
(
    SELECT
       match_date,
       team,
       result,
       goals_for,
       goals_against,
       points,
       SUM(points) OVER
          (PARTITION BY team ORDER BY match_date, team)
       AS cumulative_points
    FROM base_team_matches
       
), team_momentum_analysis AS 
(
    SELECT 
       match_date,
       team,
       result,
       goals_for,
       goals_against,
       points,
       cumulative_points,
       ROUND(AVG(points)OVER
          (PARTITION BY team ORDER BY match_date
          ROWS BETWEEN 2 PRECEDING AND CURRENT ROW),2)
       AS rolling_for_3_matches
    FROM team_cumulative_performance

), team_goal_trends AS 
(
    SELECT
       match_date,
       team,
       result,
       goals_for,
       goals_against,
       points,
       cumulative_points, 
       rolling_for_3_matches,
       SUM(goals_for) OVER 
          (PARTITION BY team ORDER BY match_date)    
       AS cumulative_goals_for,
       SUM(goals_against)  OVER 
          (PARTITION BY team ORDER BY match_date) 
       AS cumulative_goals_against
    FROM team_momentum_analysis

), final_team_form AS 
(
    SELECT 
       match_date,
       team,
       result,
       goals_for,
       goals_against,
       points,
       cumulative_points, 
       rolling_for_3_matches,
       cumulative_goals_for,
       cumulative_goals_against,
       CASE 
         WHEN rolling_for_3_matches >= 2 THEN 'GOOD FORM'
         WHEN rolling_for_3_matches >= 1 THEN 'FORM'
         ELSE 'BAD FORM'
       END AS form_status
    FROM team_goal_trends
       
)
SELECT 
    match_date,
    team,
    result,
    goals_for,
    goals_against,
    points,
    cumulative_points, 
    rolling_for_3_matches,
    cumulative_goals_for,
    cumulative_goals_against,
    form_status
FROM final_team_form