-- =====================================================
-- Author:   Gabriela Olivera
-- Course:   Data Visualisation and Business Intelligence (Level 7)
-- Project:  Assignment 3 - KiwiScreens movie investment analysis
-- File:     01_cleaning_export.sql
-- Purpose:  Clean the data and build the two tables that go into Power BI
-- Database: imdb_simplified.db (SQLite)
-- Note:     Read-only. Nothing here changes the original database.
--           Run each query, then export the result to CSV
--           (right-click the results grid > Export results).
-- =====================================================

-- Cleaning rules (see docs/decisions-log.md for the reasons):
--   1. titleType = 'movie'
--   2. has a rating
--   3. startYear between 2005 and 2024
--   4. runtimeMinutes between 40 and 240
--   5. genres is not missing
--   6. isAdult = 0
--   7. at least 100 votes

-- -----------------------------------------------------
-- QUERY A: movies table (one row per movie)  -> export as movies.csv
-- -----------------------------------------------------
SELECT
    b.tconst                         AS movie_id,
    b.primaryTitle                   AS title,
    b.startYear                      AS release_year,
    (b.startYear / 10) * 10          AS decade,
    b.runtimeMinutes                 AS runtime_min,
    r.averageRating                  AS rating,
    r.numVotes                       AS votes,
    b.genres                         AS genres_original,
    CASE WHEN INSTR(b.genres, ',') > 0
         THEN 'Multiple genres'
         ELSE 'Single genre' END     AS genre_type
FROM title_basics AS b
JOIN title_ratings AS r ON b.tconst = r.tconst
WHERE b.titleType = 'movie'
  AND b.startYear BETWEEN 2005 AND 2024
  AND b.runtimeMinutes BETWEEN 40 AND 240
  AND b.genres IS NOT NULL
  AND b.isAdult = 0
  AND r.numVotes >= 100;

-- -----------------------------------------------------
-- QUERY B: genres table (one row per movie and genre) -> export as genres.csv
-- A movie with 'Comedy,Drama' becomes two rows, linked to movies by movie_id.
-- -----------------------------------------------------
WITH clean_movies AS (
    SELECT b.tconst, b.genres || ',' AS rest
    FROM title_basics AS b
    JOIN title_ratings AS r ON b.tconst = r.tconst
    WHERE b.titleType = 'movie'
      AND b.startYear BETWEEN 2005 AND 2024
      AND b.runtimeMinutes BETWEEN 40 AND 240
      AND b.genres IS NOT NULL
      AND b.isAdult = 0
      AND r.numVotes >= 100
),
split(movie_id, genre, rest) AS (
    SELECT tconst, '', rest FROM clean_movies
    UNION ALL
    SELECT movie_id,
           SUBSTR(rest, 1, INSTR(rest, ',') - 1),
           SUBSTR(rest, INSTR(rest, ',') + 1)
    FROM split
    WHERE rest <> ''
)
SELECT movie_id, genre
FROM split
WHERE genre <> '';
