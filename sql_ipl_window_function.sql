use wdfunction;

-- Fixing dates from the table
SELECT
    *
FROM
    deliveries;

ALTER TABLE deliveries
ADD COLUMN match_date DATE;

UPDATE deliveries
SET
    match_date = STR_TO_DATE (date, '%M %e, %Y');

SELECT
    *
FROM
    matches;

ALTER TABLE matches
ADD COLUMN match_date DATE;

UPDATE matches
SET
    match_date = STR_TO_DATE (date, '%M %e, %Y');

SELECT
    *
FROM
    deliveries;

SELECT
    *
FROM
    matches;

SELECT
    *
FROM
    pt;

-- 1. Rank all teams by wins using RANK(). Show RANK and DENSE_RANK side by side and see where they differ.
Select
    team,
    wins,
    RANK() OVER (
        ORDER BY
            wins DESC
    ) as rnk,
    DENSE_RANK() OVER (
        ORDER BY
            wins DESC
    ) as d_rank
from
    pt;

-- 2. Give each team a number from 1 to 10 by points.
Select
    team,
    points,
    ROW_NUMBER() OVER (
        ORDER BY
            points DESC
    ) as rnk
from
    pt;

-- 3. Rank the teams by nrr (net run rate), highest first.
SELECT
    team,
    nrr,
    RANK() Over (
        order by
            nrr desc
    ) as rnk
from
    pt;

-- 4. Show each team's points next to the points of the team above it.
SELECT
    team,
    points,
    LAG (points) over (
        order by
            points desc
    ) as pervious_team_point
from
    pt;

-- 5. Show the points difference between each team and the next team below it.
SELECT
    team,
    points,
    nrr,
    LEAD (points) OVER (
        ORDER BY
            points DESC,
            nrr DESC
    ) AS next_team_points,
    points - LEAD (points) OVER (
        ORDER BY
            points DESC,
            nrr DESC
    ) AS points_diff
FROM
    pt;

-- 6. Show each team's points next to the average points of all teams.
SELECT
    team,
    points,
    AVG(points) OVER () as avg_pt
from
    pt;

-- 7.Number all matches in date order.
SELECT
    match_id,
    team1,
    team2,
    match_date,
    ROW_NUMBER() Over (
        ORDER BY
            match_date
    ) as rnk
FROM
    matches;

-- 8.Within each stage, rank matches by first_ings_score (highest first).
select
    stage,
    match_id,
    first_ings_score,
    RANK() OVER (
        PARTITION BY
            stage
        order by
            first_ings_score desc
    ) as rk
from
    matches;

-- 9. Show each match's first_ings_score next to the highest score at the same venue.
SELECT
    match_id,
    venue,
    first_ings_score,
    MAX(first_ings_score) OVER (
        PARTITION BY
            venue
    ) AS highest_at_venue
FROM
    matches;

-- 10. Split the teams into a top half and a bottom half by points in pt. 
SELECT
    team,
    points,
    nrr,
    Ntile (2) over (
        order by
            points desc,
            nrr desc
    ) as grp
from
    pt;

-- 11 Show a running total of first_ings_score by match_date. This is a running total over the whole table, with no PARTITION BY.
SELECT
    match_id,
    match_date,
    sum(first_ings_score) OVER (
        order by
            match_date,
            match_id ROWS BETWEEN UNBOUNDED PRECEDING
            AND CURRENT ROW
    ) AS runig_total
from
    matches;

-- 12 Show a running total of runs_of_bat for each striker, ball by ball. This is a running total for each batter, using PARTITION BY
SELECT
    match_no,
    match_date,
    striker,
    runs_of_bat,
    SUM(runs_of_bat) OVER (
        PARTITION BY
            striker
        ORDER BY
            match_date,
            match_no,
            innings,
            `over` ROWS BETWEEN UNBOUNDED PRECEDING
            AND CURRENT ROW
    ) AS running_runs
FROM
    deliveries;