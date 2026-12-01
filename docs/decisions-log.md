# Decisions log (Assignment 3)
Author: Gabriela Olivera
Purpose: record every cleaning decision, how many movies it removed and why.
This is the raw material for Question 3 of the Word template (validation).
Write the final reasoning in your own words.

## Business definition
"Movie" = a title with titleType = 'movie' in title_basics (excludes episodes, shorts, series, videos).

## Cleaning funnel (counts checked in SQLite)
| Step | Rule | Movies left | Removed | Why (edit in your own words) |
|---|---|---|---|---|
| 1 | titleType = 'movie' | 427,478 | | KiwiScreens wants to invest in movies, not TV or shorts |
| 2 | Has a rating | 176,616 | 250,862 | Cannot analyse quality without a rating |
| 3 | Has a release year | 176,582 | 34 | Needed for trends over time |
| 4 | Year 2005 to 2024 | 174,101 | 2,481 | Database starts in 2005. 2025 is incomplete and 2026+ are announced projects |
| 5 | Has runtime | 157,620 | 16,481 | Needed for the duration analysis |
| 6 | Runtime 40 to 240 min | 157,233 | 387 | Removes errors (max was 59,460 min) and non feature-length titles |
| 7 | Has genre | 155,719 | 1,514 | Needed for the genre analysis |
| 8 | Not adult content | 155,589 | 130 | Not relevant to the investor |
| 9 | At least 100 votes | **74,159** | 81,430 | Ratings with very few votes are unreliable and distort averages |
| 10 | At least 1,000 votes (ranking only) | 26,206 | | Applied as a filter in Power BI for the top-rated list |

## Other findings (for the validation answer)
- tconst is unique (427,478 movies, 427,478 distinct IDs): no true duplicates.
- Repeated titles such as "Untitled" are different movies with no year, not duplicates.
- 105,134 movies have no year, but 105,100 of them have no rating, so step 2 already removes them.
- Average rating of rated movies before the votes filter: 6.27. After the filter (74,159 movies): 5.79.
- Average rating rises in 2024 (6.54) and 2025 (6.93) before filtering: recent movies have few votes, so this may not be real quality growth. Check again after the votes filter.
- Genre comes as one text cell ("Comedy,Drama"), so it is split into a separate genres table (146,421 rows, 25 genres).

## Tables exported to Power BI
- movies.csv: 74,159 rows (movie_id, title, release_year, decade, runtime_min, rating, votes, genres_original, genre_type)
- genres.csv: 146,421 rows (movie_id, genre). Linked to movies by movie_id (one movie to many genres).

## Control numbers for validation (script 03)
- Number of movies: 74,159
- Year range: 2005 to 2024
- Genre rows: 146,421

---

# Progress log (updated 22 Nov 2026)
Write the final reasoning in your own words. These notes are raw material only.

## A. Data loading and types (Power BI)
- Loaded movies.csv (74,159 rows) and genres.csv (146,421 rows) with Get data > Text/CSV.
- movies.csv types detected correctly: movie_id, title, genres_original, genre_type = Text; release_year, decade, runtime_min, votes = Whole number; rating = Decimal number.
- genres.csv: Power BI did not detect headers. Fixed with Use First Row as Headers (steps: Source, Changed Type, Promoted Headers, Changed Type1). Both columns Text.
- Checked the CSV files outside Power BI: movies.csv originally had no header row (added it), genres.csv had it. Every movie_id in genres exists in movies (74,159 of 74,159, none missing).
- Type classification (Module 1): movie_id, title, genre = categorical nominal; release_year, decade = date used as discrete numeric or category; runtime_min, rating = numerical continuous; votes = numerical discrete.

## B. Data model decisions
- Relationship movies (1) to genres (many) on movie_id, detected automatically.
- Changed cross-filter direction from Single to Both. Reason: the genre filter has to filter the movie measures (rating, runtime, votes). With Single, a genre filter would not reach the movies table and every genre would show the same numbers.
- Genres split into its own table (one row per movie and genre) because genre comes as one text cell ("Comedy,Drama").
- Created bins (groups): rating bins of 0.5 for the rating histogram; runtime bins of 10 minutes for the duration histogram. The original columns are untouched.
- Created two measures so numbers show a thousands separator: Number of Movies = DISTINCTCOUNT(movies[movie_id]) and Average Votes = AVERAGE(movies[votes]) (Measure tools > Format > Whole number > comma).

## C. Cleaning decisions (summary, details in the funnel above)
- Dataset: 74,159 movies (2005 to 2024, 40 to 240 min, not adult, 100+ votes).
- IMPORTANT finding for Top rated page: with 1,000+ votes the top 10 are almost unknown movies (number 1 had 9.7 with only 1,087 votes and The Dark Knight did not make the top 10). With 10,000+ votes (6,869 movies) the ranking is recognisable and more reliable. Decision: Top rated page uses a page-level filter of votes >= 10,000.
- Ratings with few votes are unreliable. Average rating falls from 6.27 (all rated movies) to 5.79 (100+ votes) to 6.44 (10,000+ votes).
- 2025 excluded (incomplete), 2026 to 2032 excluded (announced projects). Recent years may look lower because new movies have fewer votes (2024: 3,709 movies against 4,879 in 2019).

## D. Dashboard design decisions
- Structure: 4 pages following Shneiderman (Overview first, then zoom and filter, then details): Overview, Top rated, Trends, Genres. Not copied from the instructor draft (that was a rough demo, one dense page).
- Z-pattern: title top left, KPI cards in a row, largest chart top left (movies per year), filters at the bottom.
- Canvas 1920 x 1080, margin 20, same grid on every page (title X20 Y2 W1898 H93; cards Y105 H161 W461; charts from Y286; filters Y949).
- Chart type choices (Module 2): line = trend over time; column histogram = distribution of a continuous variable (rating, runtime); horizontal bars = ranking with long labels; scatter = relationship between two numeric variables (votes and rating); table = exact values (top 10 details). No pie charts (bars compare length, which is more accurate than angle).
- Titles written for the CEO, not technical ("Movies released per year", "How are ratings distributed?"). Removed grey technical subtitles ("by release_year") and card labels ("Count of movie_id") to avoid clutter (Module 1).
- Display units set to None so numbers show 74,159 and 2005 instead of 74K and 2K.
- Smoothing turned off on the line chart so it shows the real data (no invented curves).
- Axis titles added with units ("Number of movies", "Runtime (minutes)").
- Scatter votes axis set to logarithmic scale because a few movies have millions of votes and squash the rest.
- Top 10 chart can show more than 10 bars when ratings tie (Top N includes ties). Mention in the report.
- Decade filter as tile buttons; Genre as dropdown; Runtime and Votes as Between sliders. Decade slicer is synced across pages (global filter). Before submitting: leave all filters with nothing selected.
- Same text and card formats copied between pages for consistency.

## E. Validation checks done so far (for Question 3)
- Cards vs SQL/CSV: 74,159 movies, average rating 5.79, first year 2005, last year 2024 (match).
- Decade filter: 2000s = 13,161, 2010s = 40,290, 2020s = 20,708, total 74,159 (to be confirmed by you).
- Movies per year chart vs CSV counts: 2005 = 2,246; peak 2019 = 4,879; 2020 = 3,691.
- Rating histogram vs CSV: bin 6.0 to 6.5 = 11,871 movies (highest); median 6.0, mean 5.79.
- Runtime histogram vs CSV: bin 90 to 100 = 20,673 (highest); median 96, mean 100.5; 70.7% of movies last 75 to 110 min.
- Top rated page: 6,869 movies, average rating 6.44, highest 9.2, average votes 91,189 (match CSV). Top of ranking matches CSV.
- Tool behaviour learned: Count vs Count Distinct with blanks (Module 6). Our dataset has no blank movie_id so both give 74,159. Mention in the report.
- Errors found and fixed along the way (good examples of validation): headers missing in genres.csv; scatter error (Values plus unaggregated fields); Top N filter defaulted to Count of rating (changed to Average); table sorted by title instead of rating; text box width error (set Width before Horizontal position); a slicer with a leftover selection (Genre = Adventure) changed the cards to 1,124 movies.

## F. Findings so far (for Question 2 and 3)
- Market: movies with 100+ votes almost doubled from 2005 (2,246) to 2019 (4,879), dropped in 2020 (3,691), recovered in 2022 (4,674) and fell again in 2024 (3,709, partly because recent movies have fewer votes).
- Ratings: centred around 6.0 (median), slightly skewed to the low side; only 19.8% of movies reach 7+ and 3.1% reach 8+.
- Length: typical movie lasts about 96 minutes (median); 2.7% are over 150 minutes.
- Top rated (10,000+ votes): only 4.7% reach 8+ (320 movies). More votes tend to go with higher ratings but the link is weak (correlation 0.26 with log of votes). Average rating by votes band: 6.29 (10k to 50k), 6.49 (50k to 200k), 7.08 (200k to 1M), 8.28 (1M+, only 28 movies). Correlation is not causation (Module 2).

## Update 23 Nov: Trends, Genres, conditional formatting, validation

### H. Trends page decisions
- 4 charts, no KPI cards: average rating per year (line), average movie length per year (line), genre mix by decade (100% stacked column), average rating by runtime (clustered column).
- Line charts use Interpolation type Linear (not Smooth) so the lines do not suggest values between years that were not measured.
- Genre mix by decade: Top 8 genres only (Top N filter by Number of Movies), to avoid 25 colours. X axis set to Categorical, sorted by decade ascending (2000, 2010, 2020).
- Chart 4 uses the 10-minute runtime bins. Y axis starts at 0 (bars must start at zero).
- Filters: Genre dropdown and Number of votes (Between). Edit interactions: the Genre slicer does NOT filter "Genre mix by decade" (one genre would make a single 100% bar).
- Votes slicer: numeric input boxes cannot be hidden in this Power BI version, kept as is (same as Runtime slicer on Top rated).

### I. Genres page decisions
- No KPI cards. Layout changed to give the heatmap more width: bar charts W520 (X20, X560), matrix W818 (X1100).
- Chart 1 Movies by genre: a movie with several genres counts once in each genre, so the bars add up to 146,421 (not 74,159).
- Chart 2 Average rating by genre, chart 3 heatmap (matrix) of rating distribution by genre.
- Heatmap shows the percentage of each genre's movies per rating range (measure Share of Genre Movies), not counts, so small and large genres can be compared. Rating ranges of 1 point (group "rating (bins) 2") instead of 0.5, because 19 columns did not fit. Column "7.00" means ratings from 7.0 to 7.99.
- Measure: Share of Genre Movies = DIVIDE([Number of Movies], CALCULATE([Number of Movies], REMOVEFILTERS(movies[rating (bins) 2]))). First version removed the filter of the old bins column, so every cell showed 100%. Fixed by pointing it to the new column.
- Heatmap colour: gradient white to dark blue, maximum set to a custom value of 0.5 so single-movie genres at 100% (Game-Show) do not dominate the scale. White font for cells of 30% or more.
- Filters: Decade (tile), Number of votes (between), Genre type (dropdown).

### J. Conditional formatting (orange = highlight, grey = caution)
- Genres chart 1: Drama (30,000+ movies) in orange.
- Genres chart 2: genres below the overall average rating (5.79) in grey. Summarization must be Average (it was Count at first, which painted the chart wrongly). The 5.79 is typed by hand in the rule.
- Trends chart 4: runtime ranges with fewer than 100 movies in grey (less reliable, mostly 190+ minutes).
- Overview rating histogram: ratings of 7 or more in orange (about 20% of movies).
- Top rated scatter: ratings of 8 or more in orange (4.7% of movies with 10,000+ votes). Top 10 table: data bars on rating, sorted descending.

### K. Issue found by validation: duplicate titles in "Highest-rated movies"
- SQL showed 7 movies with rating 8.7 and 10,000+ votes, the Power BI chart showed 6.
- Cause: the chart grouped by title. Two different movies are called "Resurrection" (2018, rating 8.7, 17,120 votes and 2022, rating 5.9, 13,191 votes). Power BI averaged them (7.3) and dropped them out of the Top N.
- Fix: new calculated column title (year) = movies[title] & " (" & movies[release_year] & ")", used as the axis and in the Top N filter. The chart now shows 16 movies (10 ranks plus ties at 8.8 and 8.7).
- Chart title says "top 10, ties included" because Power BI keeps all movies tied at the cut-off.

### L. Validation results (02_validation.sql, temp view clean_movies)
- V1 Overview cards: 74,159 movies, 74,159 distinct, average rating 5.79, years 2005 and 2024. Match.
- V2 Movies per year: all 20 years match the line chart. Decade totals 13,161 + 40,290 + 20,708 = 74,159. Match.
- V3 Top rated cards: 6,869 movies, average rating 6.44, highest 9.2, average votes 91,189. Match.
- V4 Top 10 list: titles and ratings match, after fixing the duplicate title issue (section K).
- V5 Genres: 25 of 25 genres match for number of movies and average rating.
- V6 Heatmap: Documentary, Drama and Horror percentages per rating range match.
- V7 Average rating per year: matches the Trends line chart (5.87 in 2005, 5.61 in 2020, 6.02 in 2024).
- V9 Data quality: duplicate ids 0, blank rating 0, blank runtime 0, blank year 0.

### M. Findings to use in the report
- Drama is the biggest genre (36,338) but rates 6.0, about the market average. Horror (9,678 movies) has the lowest average (4.5) and most of its movies sit between 3.0 and 5.99.
- Documentary, Biography, History and Music combine volume with high ratings (6.6 to 7.0). Talk-Show, News and Game-Show rate highest but have 3, 162 and 1 movies, so they are not reliable.
- Average rating is flat around 5.8 for 2005 to 2019, dips in 2020 (5.61) and recovers to 6.02 in 2024. Average length is about 100 minutes, 97.5 in 2020 and 106.7 in 2024.
- Runtime ranges above 190 minutes have fewer than 100 movies, so their high ratings are unreliable.
- Limitations: genres overlap (movies counted in each genre), IMDb ratings come from voters (not a measure of profit), 100+ votes filter, no budget or revenue data.
