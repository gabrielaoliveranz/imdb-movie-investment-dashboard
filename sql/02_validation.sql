-- =====================================================================
-- 02_validation.sql
-- Author:   Gabriela Olivera
-- Course:   University of Auckland, Level 7 Data Visualisation and BI
-- Project:  Assignment 3, KiwiScreens movie investment dashboard
-- Purpose:  Control queries to check the Power BI numbers against the
--           source database (imdb_simplified.db). Expected values are
--           written in the comments. Compare each result with the
--           dashboard and write the outcome in the Word report (Q3).
-- How to run: run the CREATE TEMP VIEW first (same SQLiteStudio tab),
--             then run each query one by one (select it, Ctrl+Enter).
-- =====================================================================

-- STEP 0: temporary view with the cleaned dataset (same filters as 01_cleaning_export.sql)
CREATE TEMP VIEW IF NOT EXISTS clean_movies AS
SELECT b.tconst AS movie_id,
       b.startYear AS release_year,
       b.runtimeMinutes AS runtime_min,
       r.averageRating AS rating,
       r.numVotes AS votes,
       b.genres AS genres
FROM title_basics AS b
JOIN title_ratings AS r ON b.tconst = r.tconst
WHERE b.titleType = 'movie'
  AND b.startYear BETWEEN 2005 AND 2024
  AND b.runtimeMinutes BETWEEN 40 AND 240
  AND b.genres IS NOT NULL
  AND b.isAdult = 0
  AND r.numVotes >= 100;

-- V1: Overview cards (Movies analysed, Average rating, First and Last year)
-- Expected: 74159 | 5.79 | 2005 | 2024
SELECT COUNT(*) AS total_movies,
       COUNT(DISTINCT movie_id) AS distinct_movies,
       ROUND(AVG(rating), 2) AS avg_rating,
       MIN(release_year) AS first_year,
       MAX(release_year) AS last_year
FROM clean_movies;

-- V2: Movies per year (Overview line chart)
-- Expected: 2005 = 2246, 2019 = 4879, 2020 = 3691, 2024 = 3709
SELECT release_year, COUNT(*) AS movies
FROM clean_movies
GROUP BY release_year
ORDER BY release_year;

-- V3: Top rated page cards (movies with 10,000+ votes)
-- Expected: 6869 | 6.44 | 9.2 | 91189
SELECT COUNT(*) AS movies_10k,
       ROUND(AVG(rating), 2) AS avg_rating,
       MAX(rating) AS highest_rating,
       ROUND(AVG(votes)) AS avg_votes
FROM clean_movies
WHERE votes >= 10000;

-- V4: Top 10 highest-rated movies (10,000+ votes)
-- Expected first rows: 9.2, then 9.0 (The Dark Knight, 3018672 votes)
SELECT b.primaryTitle, c.release_year, c.rating, c.votes
FROM clean_movies AS c
JOIN title_basics AS b ON b.tconst = c.movie_id
WHERE c.votes >= 10000
ORDER BY c.rating DESC, c.votes DESC
LIMIT 15;

-- V5: Movies and average rating per genre (Genres page, charts 1 and 2)
-- A movie with several genres counts once in each genre.
-- Expected: Drama 36338 (6.0), Comedy 21434 (5.6), Thriller 10942 (5.2),
--           Horror 9678 (4.5), Documentary 9525 (7.0), Game-Show 1, Talk-Show 3
--           Total genre rows = 146421
WITH RECURSIVE split(movie_id, rating, genre, rest) AS (
    SELECT movie_id, rating, '', genres || ',' FROM clean_movies
    UNION ALL
    SELECT movie_id, rating,
           SUBSTR(rest, 1, INSTR(rest, ',') - 1),
           SUBSTR(rest, INSTR(rest, ',') + 1)
    FROM split
    WHERE rest <> ''
)
SELECT genre,
       COUNT(*) AS movies,
       ROUND(AVG(rating), 1) AS avg_rating
FROM split
WHERE genre <> ''
GROUP BY genre
ORDER BY movies DESC;

-- V6: Heatmap check, % of each genre's movies per 1-point rating range
-- Expected: Documentary 7.x = 51%, Horror 4.x = 28%, Drama 6.x = 39%
WITH RECURSIVE split(movie_id, rating, genre, rest) AS (
    SELECT movie_id, rating, '', genres || ',' FROM clean_movies
    UNION ALL
    SELECT movie_id, rating,
           SUBSTR(rest, 1, INSTR(rest, ',') - 1),
           SUBSTR(rest, INSTR(rest, ',') + 1)
    FROM split
    WHERE rest <> ''
)
SELECT genre,
       CAST(rating AS INTEGER) AS rating_range,
       COUNT(*) AS movies,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (PARTITION BY genre), 0) AS pct_of_genre
FROM split
WHERE genre IN ('Documentary', 'Horror', 'Drama')
GROUP BY genre, CAST(rating AS INTEGER)
ORDER BY genre, rating_range;

-- V7: Average rating per year (Trends chart 1)
-- Expected: about 5.8 most years, 2020 = 5.61, 2024 = 6.02
SELECT release_year, ROUND(AVG(rating), 2) AS avg_rating
FROM clean_movies
GROUP BY release_year
ORDER BY release_year;

-- V8: Average runtime per year (Trends chart 2)
-- Expected: about 100 min, 2020 = 97.5, 2022 = 104.0, 2023 = 105.2, 2024 = 106.7
SELECT release_year, ROUND(AVG(runtime_min), 1) AS avg_runtime
FROM clean_movies
GROUP BY release_year
ORDER BY release_year;

-- V9: Data quality checks (duplicates and blanks)
-- Expected: duplicates = 0, every blank count = 0
SELECT COUNT(*) - COUNT(DISTINCT movie_id) AS duplicate_ids,
       SUM(rating IS NULL) AS blank_rating,
       SUM(runtime_min IS NULL) AS blank_runtime,
       SUM(release_year IS NULL) AS blank_year
FROM clean_movies;
