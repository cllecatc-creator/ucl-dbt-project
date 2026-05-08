WITH source_matches AS 
(
    SELECT 
         date,
         time,
         round,
         wk,
         home,
         away,
         score,
         venue
    FROM {{ source('champions_ligue_2025_2026', 'ucl_matches_clean_table') }}

), cleaning_table AS 
(
    SELECT 
        COALESCE(
           SAFE.PARSE_DATE('%d/%m/%Y', date),
           SAFE_CAST(date AS DATE)) AS match_date,
        SAFE.PARSE_TIME('%H:%M', time) AS match_time,
        round AS match_round,
        wk AS match_week,
        TRIM(REPLACE(home, '\u00A0', ' ')
        ) AS home_team,
        TRIM(REPLACE(away, '\u00A0', ' ')
        ) AS away_team,
        SAFE_CAST(
            NULLIF(SPLIT(REPLACE(TRIM(score), '–', '-'), '-')[SAFE_OFFSET(0)], '') AS INT64) AS home_goals,
        SAFE_CAST(                                                             
            NULLIF(SPLIT(REPLACE(TRIM(score), '–', '-'), '-')[SAFE_OFFSET(1)], '') AS INT64) AS away_goals,
        venue
    FROM source_matches 

), manuel_match AS 
(
    SELECT
       DATE '2026-04-29' AS match_date,
       TIME '21:00:00' AS match_time,
       'Semi-finals' AS match_round,
       'Semi-finals' AS match_week,
       'Atlético Madrid es' AS home_team,
       'eng Arsenal' AS away_team,
       1 AS home_goals,
       1 AS away_goals,
       'Manual Entry' AS venue

    UNION ALL 

    SELECT 
       DATE '2026-05-05' AS match_date,
       TIME '21:00:00' AS match_time,
       'Semi-finals' AS match_round,
       'Semi-finals' AS match_week,
       'Arsenal eng' AS home_team,
       'es Atlético Madrid' AS away_team,
       1 AS home_goals,
       0 AS away_goals,
       'Manual Entry' AS venue

    UNION ALL 

    SELECT 
       DATE '2026-05-06' AS match_date,
       TIME '21:00:00' AS match_time,
       'Semi-finals' AS match_round,
       'Semi-finals' AS match_week,
       'Bayern Munich de' AS home_team,
       'fr Paris Saint-Germain' AS away_team,
       1 AS home_goals,
       1 AS away_goals,
       'Manual Entry' AS venue