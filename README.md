# IPL-Window-Functions-SQL
IPL 2026 analysis with SQL window functions
A MySQL project that uses window functions to analyse IPL 2026 team standings, match scores and ball-by-ball batting data.

## Objective

Practise and demonstrate SQL window functions on a real sports dataset: ranking, comparing rows with `LAG` and `LEAD`, grouping with `PARTITION BY`, and running totals.

## Dataset

| Table | Rows describe | Used for |
|---|---|---|
| `pt` (points table) | One row per team | Standings, ranking, gaps between teams |
| `matches` | One row per match | Scores by stage and venue, running totals |
| `deliveries` | One row per ball | Batter-level running totals |

Source: *FILL IN: Kaggle dataset name and link*

## Tools

MySQL 8, MySQL Workbench

## Data preparation

Dates in `matches` and `deliveries` were stored as text (for example `May 27, 2026`), which sorts alphabetically instead of by time. I converted them into a real `DATE` column before using them in `ORDER BY`:

```sql
ALTER TABLE deliveries ADD COLUMN match_date DATE;
UPDATE deliveries SET match_date = STR_TO_DATE(date, '%M %e, %Y');
```

The same steps were applied to `matches`.

## Window functions covered

`RANK`, `DENSE_RANK`, `ROW_NUMBER`, `NTILE`, `LAG`, `LEAD`, `SUM() OVER`, `AVG() OVER`, `MAX() OVER`, `PARTITION BY`, and window frames with `ROWS BETWEEN`.

## Key queries

### 1. Points gap to the next team (`LEAD`)

**Question:** How far ahead is each team of the team below it?

```sql
SELECT team, points, nrr,
       LEAD(points) OVER (ORDER BY points DESC, nrr DESC) AS next_team_points,
       points - LEAD(points) OVER (ORDER BY points DESC, nrr DESC) AS points_diff
FROM pt;
```

`LEAD` reads the row below. Net run rate (`nrr`) breaks ties so the order stays stable.

**Finding:** *FILL IN: for example, which teams are closest and how large the biggest gap is.*

### 2. Rank matches by first innings score within each stage (`RANK` + `PARTITION BY`)

**Question:** Which matches had the highest first innings scores in each stage?

```sql
SELECT stage, match_id, first_ings_score,
       RANK() OVER (PARTITION BY stage ORDER BY first_ings_score DESC) AS rnk
FROM matches;
```

`PARTITION BY stage` restarts the ranking for every stage.

**Finding:** *FILL IN: the top-scoring match in each stage.*

### 3. First innings score vs the highest at the same venue (`MAX() OVER`)

**Question:** How does each match compare with the best score at its venue?

```sql
SELECT match_id, venue, first_ings_score,
       MAX(first_ings_score) OVER (PARTITION BY venue) AS highest_at_venue
FROM matches;
```

**Finding:** *FILL IN: which venue has the highest score and what that suggests.*

### 4. Top half and bottom half of the table (`NTILE`)

**Question:** Which teams are in the top half by points?

```sql
SELECT team, points, nrr,
       NTILE(2) OVER (ORDER BY points DESC, nrr DESC) AS grp
FROM pt;
```

Group 1 is the top half and group 2 is the bottom half.

**Finding:** *FILL IN: which teams sit in each half.*

### 5. Running total of first innings scores (`SUM() OVER`)

**Question:** How do first innings runs add up over the tournament?

```sql
SELECT match_id, match_date, first_ings_score,
       SUM(first_ings_score) OVER (
           ORDER BY match_date, match_id
           ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
       ) AS running_total
FROM matches;
```

The `ROWS` frame makes the total grow one match at a time, even when two matches share a date.

**Finding:** *FILL IN: total runs by the end of the tournament.*

### 6. Ball-by-ball running total for each batter (`SUM() OVER` + `PARTITION BY`)

**Question:** How does each batter's run tally build up ball by ball?

```sql
SELECT match_no, match_date, striker, runs_of_bat,
       SUM(runs_of_bat) OVER (
           PARTITION BY striker
           ORDER BY match_date, match_no, innings, `over`
           ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
       ) AS running_runs
FROM deliveries;
```

`PARTITION BY striker` gives each batter their own total. `over` is a reserved word in MySQL, so it is written with backticks.

**Finding:** *FILL IN: for example, the batter with the highest final total, checked against `SUM(runs_of_bat)` for that batter.*

**Screenshot:** *FILL IN: add an image of the first rows for one batter.*

## Other queries

The full script (`ipl_window_functions.sql`) also includes basic ranking and comparison queries: `RANK` vs `DENSE_RANK` on wins, `ROW_NUMBER` on points and on match dates, `RANK` by net run rate, `LAG` for the team above, and the league-wide average points with `AVG() OVER ()`.

## What I learned

- `OVER ()` with no `ORDER BY` calculates over all rows, while adding `ORDER BY` turns the result into a running one.
- Rows that tie in the `ORDER BY` get the same running total unless a `ROWS` frame is used.
- Text dates need converting with `STR_TO_DATE` before sorting.

## How to run

1. Create a database and import `pt`, `matches` and `deliveries` from the CSV files.
2. Run the date conversion in the Data preparation section.
3. Run `ipl_window_functions.sql`.
