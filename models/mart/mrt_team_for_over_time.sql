WITH int_team_matches_scored AS 
(
    SELECT 
        match_date,
        match_id,
        team,
        result,
        goals_for,
        goals_against,
        CASE 
          WHEN result = 'WIN' THEN 3
          WHEN result = 'DRAW' THEN 1
          WHEN result= 'LOSS' THEN 0
        END AS points,
        (goals_for - goals_against) AS goal_diff
    FROM {{ ref('int_team_matches') }}

), ordered_team_matches AS 
(
    SELECT 
        match_date,
        match_id,
        team,
        result,
        points,
        goal_diff,
        ROW_NUMBER() OVER(
            PARTITION BY team ORDER BY match_date
        ) AS match_number
    FROM int_team_matches_scored
       
), team_form_analyses AS 
(
    SELECT
       o.match_date,
       o.match_id,
       o.team,
       o.result,
       o.points,
       o.match_number,
       ROUND(AVG(om.points + (om.goal_diff * 0.5)),2) AS performance_score_last_3
    FROM ordered_team_matches AS o
    JOIN ordered_team_matches AS om 
      ON o.team = om.team
      AND om.match_number BETWEEN o.match_number - 2 AND o.match_number
      AND om.match_number <= o.match_number
    GROUP BY 
       o.match_date,
       o.match_id,
       o.team,
       o.result,
       o.points,
       o.match_number

)
SELECT
   match_date,
   match_id,
   team,
   result,
   points,
   match_number,
   performance_score_last_3,
   CASE
     WHEN performance_score_last_3 >= 2 THEN 'GOOD FORM'
     WHEN performance_score_last_3 >= 1 THEN 'OK FORM'
     ELSE 'BAD FORM'
   END AS form_status
FROM team_form_analyses
WHERE team IN ('Arsenal', 'PSG', 'Bayern Munich', 'Atlético Madrid')