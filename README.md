# IMDb Movie Investment Dashboard

**Power BI and SQL analysis of 74,159 movies (2005 to 2024) to guide a production investment decision.**

A fictional client, KiwiScreens, wants to invest in movie production. This project answers three business questions from the public IMDb dataset: which movies rate highest, how the industry has changed over time, and which genres combine volume with good ratings. It was built for the University of Auckland Level 7 Data Visualisation and Business Intelligence micro-credential.

**Tools:** SQLite (cleaning, validation), Power BI Desktop (model, DAX, dashboard).

## Business questions

1. Which movies receive the highest ratings, and is popularity linked to quality?
2. How have movie length, average rating and genre mix changed over time?
3. How do ratings compare across genres, and which genres combine many productions with good ratings?

## Dashboard

Four pages, filters at the bottom, same layout grid on every page. Blue is data, orange is a highlight, grey means "read with care".

**Overview:** key statistics, movies released per year, and the distribution of ratings and runtimes.
![Overview page](images/01-overview.png)

**Top rated:** the highest-rated movies with 10,000 or more votes, and how votes relate to rating (log scale).
![Top rated page](images/02-top-rated.png)

**Trends:** rating, length and genre mix over time, and average rating by runtime band.
![Trends page](images/03-trends.png)

**Genres:** movies, average rating and rating distribution by genre (percentage heatmap).
![Genres page](images/04-genres.png)

## Key findings

- More movies does not mean better ratings. Drama is the largest genre (36,338 movies) but averages 6.0, close to the overall 5.79.
- Documentary (7.0), Biography (6.8) and History (6.6) combine good ratings with a reasonable number of productions.
- Horror has the lowest average rating among the main genres (4.5).
- Votes and rating are only weakly related (correlation about 0.26): popular does not guarantee good.
- Ratings and average length were stable at about 5.8 and 100 minutes until 2019, dipped in 2020 and recovered to 6.02 and 106.7 minutes by 2024.
- Thriller grew from 7.6% to 11.7% of the eight largest genres between the 2000s and the 2020s.
- Limitation: IMDb has no budgets or box office, so ratings show audience opinion, not financial return.

## How the data was prepared

Source: `imdb_simplified.db` (SQLite). A movie is a title of type `movie`. Cleaning rules, applied in [`sql/01_cleaning_export.sql`](sql/01_cleaning_export.sql):

1. Title type is movie and has a rating
2. Released 2005 to 2024
3. Runtime between 40 and 240 minutes
4. Genres not missing, not adult
5. At least 100 votes (the average rating moves from 6.27 to 5.79 with this filter)

Result: two tables, `movies` (74,159 rows) and `genres` (146,421 rows, 25 genres, one row per movie and genre), linked one to many in Power BI. A movie with several genres is counted once in each genre.

![Data model](images/05-data-model.png)

## Validation

Every key number was recalculated in SQL and compared with Power BI, at three levels: dataset (no duplicate IDs, no blanks, all genre IDs match), calculations (cards, movies per year, all 25 genres, heatmap percentages, decade totals) and visuals (filters, axes, sorting, colours). Script: [`sql/02_validation.sql`](sql/02_validation.sql).

![SQL validation of the overview cards](images/06-sql-validation.png)

Problems found and fixed during validation:

- **Duplicate titles:** two different movies called "Resurrection" were merged in the top chart. Fixed by using a title and year column.
- **Heatmap showing 100%:** the measure removed the filter from the old rating bins. Fixed by pointing it to the new bins.
- **Wrong colour rule:** conditional formatting counted ratings instead of averaging them. Fixed the summarisation.
- **Filter interaction:** the genre mix chart collapsed to one bar when a genre was selected. Excluded it from that slicer.

Design and modelling decisions are in [`docs/decisions-log.md`](docs/decisions-log.md).

## Repository contents

```
images/   dashboard screenshots
sql/      cleaning and validation scripts
docs/     decisions log
```

## Data note

The data comes from the IMDb non-commercial datasets, so the database, CSV exports and the `.pbix` file are not included here. Run the SQL against your own copy of the IMDb data to rebuild the tables.

## Author

Gabriela Olivera, data analyst, Mount Maunganui, New Zealand. [gabrielaolivera.nz](https://gabrielaolivera.nz)
