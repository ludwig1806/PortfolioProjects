# Video Game Sales Analysis

## 1. Project Overview
This project analyzes a video game sales dataset with MySQL and Microsoft Excel to find out which platforms, genres, publishers, games and regions account for the most sales, and how sales are distributed across release years.

## 2. Business Questions
1. How has the number of video game releases changed over the years?
2. Which platforms have generated the highest global sales?
3. Which genres perform best in terms of global sales?
4. Which publishers generate the highest global sales?
5. Which video games have the highest global sales?
6. How do video game sales differ across regions?
7. Which games are available on the most platforms?

## 3. Dataset
- **Dataset:** [Video Game Sales (Kaggle)](https://www.kaggle.com/datasets/gregorut/videogamesales), scraped from VGChartz
- **Records:** 16,598 raw; 16,597 after removing one duplicate
- **Unit:** sales are in millions of copies
- **File:** `vgsales.csv`

| Column | Description |
|---|---|
| Rank | Ranking by global sales |
| Name | Video game title |
| Platform | Gaming platform |
| Year | Release year |
| Genre | Video game genre |
| Publisher | Game publisher |
| NA_Sales | Sales in North America |
| EU_Sales | Sales in Europe |
| JP_Sales | Sales in Japan |
| Other_Sales | Sales in other regions |
| Global_Sales | Total worldwide sales |

## 4. Tools & Technologies
- **MySQL:** data cleaning, validation and exploratory data analysis
- **Microsoft Excel:** PivotTables, PivotCharts, slicers and dashboard

## 5. Project Workflow

### 5.1 Data Cleaning (SQL)
- Copied the raw table into staging tables to preserve the original data.
- Removed 1 duplicate (all columns identical except `Rank`): *Wii de Asobu: Metroid Prime*.
- Trimmed `Name`, and trimmed and lowercased `Platform`, `Genre` and `Publisher`.
- Set invalid `Year` values (`N/A`) to `NULL` (270 records) and converted the column to `INT`.
- Set placeholder `Publisher` values (`N/A`, `Unknown`) to `NULL` (261 records).
- Checked for missing and negative values and for regional-vs-global sales consistency.

### 5.2 Exploratory Data Analysis
Releases by year, descriptive statistics, regional contribution, yearly sales, and rankings of games, platforms, genres and publishers.

### 5.3 Dashboard (Excel)
The Excel dashboard is built on the **raw** data (16,598 records), so its totals differ very slightly from the SQL results (for example, 8,920.44M vs. 8,920.42M global sales).

## 6. Key Findings
All figures below come from the cleaned data.

- **Scale:** 8,920.42M copies in total. The mean per record is 0.54M but the median is only 0.17M.
- **Concentration:** the top 10% of records generate 58.8% of sales; the top 1% generate 21.0%.
- **Regions:** North America 49.3%, Europe 27.3%, Japan 14.5%, Other 8.9%.
- **Platforms:** PS2 (1,255.64M), X360 (979.96M), PS3 (957.84M), Wii (926.69M), DS (822.49M). By region the leaders are X360 (North America), PS3 (Europe), DS (Japan) and PS2 (Other).
- **Genres:** Action (19.6%), Sports (14.9%) and Shooter (11.6%) lead. Platform games have the highest average per record (0.94M). Japan differs: Role-Playing is first with 27.3% of its sales.
- **Publishers:** Nintendo leads (1,786.54M, 20.0%), followed by Electronic Arts (1,110.32M) and Activision (727.46M). Nintendo accounts for 35.3% of Japanese sales.
- **Games (combined across platforms):** Wii Sports (82.74M), Grand Theft Auto V (55.92M), Super Mario Bros. (45.31M), Tetris (35.84M), Mario Kart Wii (35.82M).
- **Multi-platform titles:** *Need for Speed: Most Wanted* appears on the most platforms (10). This groups by title, so it combines the 2005 and 2012 games.
- **Release years:** 2009 (1,431) and 2008 (1,428) have the most records. Games released in 2008 have the highest total sales (678.90M).

## 7. Business Insights
These are interpretations to test further, not proven causes.

- **Localize the portfolio.** Japan's preference for Role-Playing games and the DS differs clearly from Western markets.
- **Do not plan around the average.** Sales are heavily skewed toward a few hits, so the median is a more realistic benchmark for a typical release.
- **Volume is not efficiency.** Action has the most records, while Platform and Shooter games sell more per record. This says nothing about profit, because the data has no cost or price information.

## 8. Data Visualization
<!-- Add a dashboard screenshot: ![Dashboard](images/dashboard.png) -->

## 9. Limitations
- `Year` is the release year. Sales are totals per game, not sales made during that year.
- Recent years are incomplete (2017 and 2020 have only 4 records combined), so the drop after 2011 should not be read as proof of a market decline.
- The data covers VGChartz estimates of unit sales and should not be treated as revenue or as complete digital sales.
- `Publisher` is missing for 261 records (originally `N/A` or `Unknown`); they are set to `NULL` in SQL.
- Regional values do not always add up exactly to `Global_Sales`; differences are at most 0.02M, consistent with rounding.

## 10. Repository Structure
```
Video Game Sales/
├── EXCEL/
│   └── vgsales_analysis.xlsx
├── SQL/
│   └── vgsales_analysis.sql
├── vgsales.csv
└── README.md
```

## 11. Conclusion
North America is the largest market in this dataset, and sales are concentrated in a small number of titles, platforms and publishers. PS2 is the best-selling platform, Action the best-selling genre and Nintendo the leading publisher. Japan follows a distinct pattern, so regional results are more useful than global totals alone.

## 12. Future Improvements
- Add review scores, price or marketing data to study what is associated with higher sales.
- Separate games that share a title but were released in different years.
- Rebuild the analysis in Python, or the dashboard in Power BI or Tableau.

## 13. Author
**Alexander Ludwig**
- GitHub: https://github.com/ludwig1806
- LinkedIn: https://www.linkedin.com/in/ludwigagu/
