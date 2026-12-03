SELECT column_name
FROM information_schema.columns
WHERE table_name = 'deliveries'
ORDER BY ordinal_position;


CREATE TABLE deliveries (
    match_id INTEGER,
    inning INTEGER,
    batting_team VARCHAR(100),
    bowling_team VARCHAR(100),
    over INTEGER,
    ball NUMERIC(4,1),
    batter VARCHAR(100),
    bowler VARCHAR(100),
    non_striker VARCHAR(100),
    batsman_runs INTEGER,
    extra_runs INTEGER,
    total_runs INTEGER,
    extras_type VARCHAR(30),
    is_wicket INTEGER,
    player_dismissed VARCHAR(100),
    dismissal_kind VARCHAR(50),
    fielder VARCHAR(100)
);

SELECT COUNT(*)
FROM deliveries;

SELECT
    match_id,
    SUM(total_runs) AS total_runs
FROM deliveries
GROUP BY match_id
ORDER BY total_runs DESC
LIMIT 10;

SELECT
    batting_team,
    SUM(total_runs) AS total_runs
FROM deliveries
GROUP BY batting_team
ORDER BY total_runs DESC;

SELECT
    winner,
    COUNT(*) AS total_wins
FROM matches
WHERE winner IS NOT NULL
GROUP BY winner
ORDER BY total_wins DESC;

SELECT COUNT(*) AS toss_and_match_wins
FROM matches
WHERE toss_winner = winner;

SELECT
    COUNT(*) AS total_toss_wins,
    SUM(CASE WHEN toss_winner = winner THEN 1 ELSE 0 END) AS matches_won,
    ROUND(
        SUM(CASE WHEN toss_winner = winner THEN 1 ELSE 0 END) * 100.0
        / COUNT(*), 2
    ) AS win_percentage
FROM matches
WHERE toss_winner IS NOT NULL;

SELECT
    season,
    winner,
    COUNT(*) AS total_wins
FROM matches
WHERE winner IS NOT NULL
GROUP BY season, winner
ORDER BY total_wins DESC
LIMIT 10;

SELECT
    batter,
    SUM(batsman_runs) AS total_runs
FROM deliveries
GROUP BY batter
ORDER BY total_runs DESC
LIMIT 10;

SELECT
    bowler,
    SUM(is_wicket) AS total_wickets
FROM deliveries
WHERE dismissal_kind NOT IN ('run out', 'retired hurt', 'obstructing the field')
GROUP BY bowler
ORDER BY total_wickets DESC
LIMIT 10;

SELECT
    venue,
    COUNT(*) AS total_matches
FROM matches
WHERE venue IS NOT NULL
GROUP BY venue
ORDER BY total_matches DESC
LIMIT 10;

SELECT
    batting_team,
    ROUND(AVG(total_runs), 2) AS average_runs
FROM deliveries
GROUP BY batting_team
ORDER BY average_runs DESC;

SELECT
    d.batting_team,
    ROUND(
        SUM(d.total_runs) * 1.0 / COUNT(DISTINCT d.match_id),
        2
    ) AS average_runs_per_match
FROM deliveries d
JOIN matches m
    ON d.match_id = m.id
GROUP BY d.batting_team
ORDER BY average_runs_per_match DESC;

SELECT
    match_id,
    inning,
    batting_team,
    SUM(total_runs) AS innings_runs
FROM deliveries
GROUP BY match_id, inning, batting_team
ORDER BY innings_runs DESC
LIMIT 10;

SELECT
    bowler,
    SUM(total_runs - CASE
        WHEN extras_type IN ('byes', 'legbyes') THEN extra_runs
        ELSE 0
    END) AS runs_conceded,

    COUNT(*) FILTER (
        WHERE extras_type NOT IN ('wides', 'noballs')
           OR extras_type IS NULL
    ) AS legal_balls,

    ROUND(
        SUM(total_runs - CASE
            WHEN extras_type IN ('byes', 'legbyes') THEN extra_runs
            ELSE 0
        END) * 6.0
        /
        NULLIF(COUNT(*) FILTER (
            WHERE extras_type NOT IN ('wides', 'noballs')
               OR extras_type IS NULL
        ), 0),
        2
    ) AS economy_rate

FROM deliveries
GROUP BY bowler
HAVING COUNT(*) FILTER (
    WHERE extras_type NOT IN ('wides', 'noballs')
       OR extras_type IS NULL
) >= 1200
ORDER BY economy_rate ASC
LIMIT 10;

SELECT
    player_of_match,
    COUNT(*) AS total_awards
FROM matches
WHERE player_of_match IS NOT NULL
GROUP BY player_of_match
ORDER BY total_awards DESC
LIMIT 10;

SELECT
    winner,
    COUNT(*) AS chase_wins
FROM matches
WHERE result = 'wickets'
  AND winner IS NOT NULL
GROUP BY winner
ORDER BY chase_wins DESC
LIMIT 10;

SELECT
    team,
    COUNT(*) AS total_losses
FROM (
    SELECT team1 AS team, winner
    FROM matches

    UNION ALL

    SELECT team2 AS team, winner
    FROM matches
) AS all_teams
WHERE team <> winner
  AND winner IS NOT NULL
GROUP BY team
ORDER BY total_losses DESC
LIMIT 10;

SELECT
    winner,
    COUNT(*) AS wins_by_runs
FROM matches
WHERE result = 'runs'
  AND winner IS NOT NULL
GROUP BY winner
ORDER BY wins_by_runs DESC
LIMIT 10;

SELECT
    batter,
    COUNT(*) AS total_sixes
FROM deliveries
WHERE batsman_runs = 6
GROUP BY batter
ORDER BY total_sixes DESC
LIMIT 10;

SELECT
    batter,
    COUNT(*) AS total_fours
FROM deliveries
WHERE batsman_runs = 4
GROUP BY batter
ORDER BY total_fours DESC
LIMIT 10;

SELECT
    m.season,
    d.batter,
    SUM(d.batsman_runs) AS highest_score
FROM deliveries d
JOIN matches m
    ON d.match_id = m.id
GROUP BY m.season, d.match_id, d.inning, d.batter
ORDER BY m.season, highest_score DESC;


SELECT
    match_id,
    bowler,
    COUNT(*) AS wickets
FROM deliveries
WHERE is_wicket = 1
  AND dismissal_kind NOT IN (
      'run out',
      'retired hurt',
      'obstructing the field'
  )
GROUP BY match_id, bowler
ORDER BY wickets DESC
LIMIT 10;

WITH team_matches AS (
    SELECT team1 AS team, winner FROM matches
    UNION ALL
    SELECT team2 AS team, winner FROM matches
)
SELECT
    team,
    COUNT(*) AS matches_played,
    SUM(CASE WHEN team = winner THEN 1 ELSE 0 END) AS matches_won,
    ROUND(
        SUM(CASE WHEN team = winner THEN 1 ELSE 0 END) * 100.0
        / COUNT(*), 2
    ) AS win_percentage
FROM team_matches
GROUP BY team
ORDER BY win_percentage DESC
LIMIT 10;

WITH team_matches AS (
    SELECT team1 AS team, winner FROM matches
    UNION ALL
    SELECT team2 AS team, winner FROM matches
)
SELECT
    team,
    COUNT(*) AS matches_played,
    COUNT(*) FILTER (WHERE team = winner) AS wins,
    COUNT(*) FILTER (
        WHERE winner IS NOT NULL AND team <> winner
    ) AS losses,
    ROUND(
        COUNT(*) FILTER (WHERE team = winner) * 100.0
        / COUNT(*), 2
    ) AS win_percentage
FROM team_matches
GROUP BY team
ORDER BY wins DESC;

WITH team_matches AS (
    SELECT team1 AS team, winner FROM matches
    UNION ALL
    SELECT team2 AS team, winner FROM matches
)
SELECT *
FROM team_matches;

SELECT
    season,
    COUNT(*) AS total_matches,
    LAG(COUNT(*)) OVER (
        ORDER BY season
    ) AS previous_season_matches
FROM matches
GROUP BY season
ORDER BY season;