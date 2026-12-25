-- ============================================================
-- VIDEO GAME SALES ANALYSIS
-- SQL Data Cleaning and Exploratory Data Analysis
-- Database: MySQL 8.0+
--
-- Workflow:
-- 1. Create a working copy of the source data.
-- 2. Remove duplicate records.
-- 3. Standardize and validate the data.
-- 4. Explore yearly, regional, game, platform, genre, and publisher sales.
--
-- Note: Run this script in order. The CREATE TABLE statements require
-- the target tables not to exist yet.
-- ============================================================


-- ============================================================
-- 0. SOURCE DATA REVIEW
-- ============================================================

SELECT *
FROM vgsales;


-- ============================================================
-- 1. DATA CLEANING
-- ============================================================

-- 1.1 Create a working copy of the source table

CREATE TABLE vgsales_stagging
LIKE vgsales;

INSERT INTO vgsales_stagging
SELECT *
FROM vgsales;


-- 1.2 Identify duplicate records

SELECT
    *,
    ROW_NUMBER() OVER (
        PARTITION BY
            `Name`,
            Platform,
            `Year`,
            Genre,
            Publisher,
            NA_Sales,
            EU_Sales,
            JP_Sales,
            Other_Sales,
            Global_Sales
    ) AS row_num
FROM vgsales_stagging;

WITH duplicate_cte AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY
                `Name`,
                Platform,
                `Year`,
                Genre,
                Publisher,
                NA_Sales,
                EU_Sales,
                JP_Sales,
                Other_Sales,
                Global_Sales
        ) AS row_num
    FROM vgsales_stagging
)
SELECT *
FROM duplicate_cte
WHERE row_num > 1;


-- 1.3 Create a staging table with a helper row number

CREATE TABLE vgsales_stagging2 (
    `Rank` INT DEFAULT NULL,
    `Name` TEXT,
    Platform TEXT,
    `Year` TEXT,
    Genre TEXT,
    Publisher TEXT,
    NA_Sales DOUBLE DEFAULT NULL,
    EU_Sales DOUBLE DEFAULT NULL,
    JP_Sales DOUBLE DEFAULT NULL,
    Other_Sales DOUBLE DEFAULT NULL,
    Global_Sales DOUBLE DEFAULT NULL,
    row_num INT
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_0900_ai_ci;

INSERT INTO vgsales_stagging2
SELECT
    *,
    ROW_NUMBER() OVER (
        PARTITION BY
            `Name`,
            Platform,
            `Year`,
            Genre,
            Publisher,
            NA_Sales,
            EU_Sales,
            JP_Sales,
            Other_Sales,
            Global_Sales
    ) AS row_num
FROM vgsales_stagging;


-- 1.4 Remove duplicate records

DELETE
FROM vgsales_stagging2
WHERE row_num > 1;


-- 1.5 Validate duplicate removal
-- Expected result: remaining_duplicate_groups = 0

SELECT
    COUNT(*) AS remaining_duplicate_groups
FROM (
    SELECT
        `Name`,
        Platform,
        `Year`,
        Genre,
        Publisher,
        NA_Sales,
        EU_Sales,
        JP_Sales,
        Other_Sales,
        Global_Sales
    FROM vgsales_stagging2
    GROUP BY
        `Name`,
        Platform,
        `Year`,
        Genre,
        Publisher,
        NA_Sales,
        EU_Sales,
        JP_Sales,
        Other_Sales,
        Global_Sales
    HAVING COUNT(*) > 1
) AS duplicate_check;

SELECT COUNT(*) AS records_after_deduplication
FROM vgsales_stagging2;


-- ============================================================
-- 2. DATA STANDARDIZATION
-- ============================================================

-- 2.1 Review game names before standardization

SELECT
    `Name`,
    COUNT(*) AS record_count
FROM vgsales_stagging2
GROUP BY `Name`
ORDER BY record_count DESC;

-- Trim leading and trailing spaces while preserving original capitalization.

UPDATE vgsales_stagging2
SET `Name` = TRIM(`Name`);

-- 2.2 Standardize platform values

SELECT
    Platform,
    COUNT(*) AS record_count
FROM vgsales_stagging2
GROUP BY Platform
ORDER BY record_count DESC;

UPDATE vgsales_stagging2
SET Platform = LOWER(TRIM(Platform));

-- 2.3 Clean Year values

SELECT COUNT(*) AS invalid_year_count
FROM vgsales_stagging2
WHERE `Year` REGEXP '[^0-9]'
   OR `Year` IS NULL
   OR TRIM(`Year`) = '';

UPDATE vgsales_stagging2
SET `Year` = NULL
WHERE `Year` REGEXP '[^0-9]'
   OR `Year` IS NULL
   OR TRIM(`Year`) = '';

-- Validate Year cleaning.
-- Expected result: remaining_invalid_year = 0.

SELECT COUNT(*) AS remaining_invalid_year
FROM vgsales_stagging2
WHERE `Year` REGEXP '[^0-9]'
   OR `Year` IS NULL
   OR TRIM(`Year`) = '';

SELECT DISTINCT `Year`
FROM vgsales_stagging2
ORDER BY `Year`;

-- 2.4 Standardize genre values

UPDATE vgsales_stagging2
SET Genre = LOWER(TRIM(Genre));

-- 2.5 Standardize publisher values

SELECT DISTINCT Publisher
FROM vgsales_stagging2
ORDER BY Publisher;

UPDATE vgsales_stagging2
SET Publisher = LOWER(TRIM(Publisher));


-- ============================================================
-- 3. DATA QUALITY VALIDATION
-- ============================================================

-- 3.1 Check missing Genre and Publisher values

SELECT
    SUM(CASE WHEN Genre IS NULL OR TRIM(Genre) = '' THEN 1 ELSE 0 END)
        AS missing_genre,
    SUM(CASE WHEN Publisher IS NULL OR TRIM(Publisher) = '' THEN 1 ELSE 0 END)
        AS missing_publisher
FROM vgsales_stagging2;

-- Review standardized category values

SELECT DISTINCT Genre
FROM vgsales_stagging2
ORDER BY Genre;

SELECT DISTINCT Publisher
FROM vgsales_stagging2
ORDER BY Publisher;


-- 3.2 Check missing Name and Platform values

SELECT
    SUM(CASE WHEN `Name` IS NULL OR TRIM(`Name`) = '' THEN 1 ELSE 0 END)
        AS missing_name,
    SUM(CASE WHEN Platform IS NULL OR TRIM(Platform) = '' THEN 1 ELSE 0 END)
        AS missing_platform
FROM vgsales_stagging2;

-- Inspect records with missing Name or Platform values

SELECT *
FROM vgsales_stagging2
WHERE `Name` IS NULL
   OR TRIM(`Name`) = ''
   OR Platform IS NULL
   OR TRIM(Platform) = '';


-- 3.3 Check missing sales values

SELECT
    SUM(CASE WHEN NA_Sales IS NULL THEN 1 ELSE 0 END) AS missing_NA_sales,
    SUM(CASE WHEN EU_Sales IS NULL THEN 1 ELSE 0 END) AS missing_EU_sales,
    SUM(CASE WHEN JP_Sales IS NULL THEN 1 ELSE 0 END) AS missing_JP_sales,
    SUM(CASE WHEN Other_Sales IS NULL THEN 1 ELSE 0 END) AS missing_other_sales,
    SUM(CASE WHEN Global_Sales IS NULL THEN 1 ELSE 0 END) AS missing_global_sales
FROM vgsales_stagging2;


-- 3.4 Check for negative sales values

SELECT *
FROM vgsales_stagging2
WHERE NA_Sales < 0
   OR EU_Sales < 0
   OR JP_Sales < 0
   OR Other_Sales < 0
   OR Global_Sales < 0;


-- 3.5 Check regional sales consistency
-- Compare only records where all sales values are present.
-- Expected result: no rows when regional totals match Global_Sales
-- within a tolerance of 0.01.

SELECT
    `Name`,
    Platform,
    NA_Sales,
    EU_Sales,
    JP_Sales,
    Other_Sales,
    Global_Sales,
    ROUND(
        NA_Sales + EU_Sales + JP_Sales + Other_Sales,
        2
    ) AS calculated_global_sales
FROM vgsales_stagging2
WHERE NA_Sales IS NOT NULL
  AND EU_Sales IS NOT NULL
  AND JP_Sales IS NOT NULL
  AND Other_Sales IS NOT NULL
  AND Global_Sales IS NOT NULL
  AND ABS(
      Global_Sales -
      (NA_Sales + EU_Sales + JP_Sales + Other_Sales)
  ) > 0.01;


-- 3.6 Convert Year to an integer after cleaning

ALTER TABLE vgsales_stagging2
MODIFY `Year` INT;


-- 3.7 Remove the helper column

ALTER TABLE vgsales_stagging2
DROP COLUMN row_num;


-- 3.8 Review the final cleaned dataset

SELECT *
FROM vgsales_stagging2;

SELECT COUNT(*) AS total_cleaned_records
FROM vgsales_stagging2;

DESCRIBE vgsales_stagging2;


-- ============================================================
-- 4. EXPLORATORY DATA ANALYSIS (EDA)
-- ============================================================

-- 4.1 Yearly game release analysis
-- Number and percentage of records by release year.

-- Years with the most game releases

SELECT
    `Year`,
    COUNT(*) AS game_records,
    ROUND(
        100.0 * COUNT(*) / SUM(COUNT(*)) OVER (),
        2
    ) AS percentage
FROM vgsales_stagging2
WHERE `Year` IS NOT NULL
GROUP BY `Year`
ORDER BY game_records DESC, `Year` DESC
LIMIT 5;

-- Years with the fewest game releases

SELECT
    `Year`,
    COUNT(*) AS game_records,
    ROUND(
        100.0 * COUNT(*) / SUM(COUNT(*)) OVER (),
        2
    ) AS percentage
FROM vgsales_stagging2
WHERE `Year` IS NOT NULL
GROUP BY `Year`
ORDER BY game_records ASC, `Year` ASC
LIMIT 5;


-- 4.2 Overall sales statistics

SELECT
    AVG(NA_Sales) AS avg_NA_sales,
    AVG(EU_Sales) AS avg_EU_sales,
    AVG(JP_Sales) AS avg_JP_sales,
    AVG(Other_Sales) AS avg_other_sales,
    AVG(Global_Sales) AS avg_global_sales,
    MIN(Global_Sales) AS min_global_sales,
    MAX(Global_Sales) AS max_global_sales,
    STDDEV(Global_Sales) AS std_global_sales
FROM vgsales_stagging2;


-- 4.3 Regional sales contribution by game record
-- NULLIF prevents division by zero when Global_Sales is zero.

SELECT
    `Name`,
    Platform,
    `Year`,
    ROUND(NA_Sales / NULLIF(Global_Sales, 0) * 100, 2) AS pct_NA,
    ROUND(EU_Sales / NULLIF(Global_Sales, 0) * 100, 2) AS pct_EU,
    ROUND(JP_Sales / NULLIF(Global_Sales, 0) * 100, 2) AS pct_JP,
    ROUND(Other_Sales / NULLIF(Global_Sales, 0) * 100, 2) AS pct_other
FROM vgsales_stagging2;


-- 4.4 Total sales by year

SELECT
    `Year`,
    SUM(NA_Sales) AS total_NA_sales,
    SUM(EU_Sales) AS total_EU_sales,
    SUM(JP_Sales) AS total_JP_sales,
    SUM(Other_Sales) AS total_other_sales,
    SUM(Global_Sales) AS total_global_sales
FROM vgsales_stagging2
WHERE `Year` IS NOT NULL
GROUP BY `Year`
ORDER BY `Year`;


-- 4.5 Top games by total global sales
-- Sales are aggregated by game title across all platforms.

WITH game_sales AS (
    SELECT
        `Name`,
        SUM(Global_Sales) AS total_global_sales
    FROM vgsales_stagging2
    WHERE `Name` IS NOT NULL
    GROUP BY `Name`
)
SELECT
    `Name`,
    ROUND(total_global_sales, 2) AS total_global_sales,
    ROUND(
        100.0 * total_global_sales /
        NULLIF(SUM(total_global_sales) OVER (), 0),
        2
    ) AS sales_percentage
FROM game_sales
ORDER BY total_global_sales DESC, `Name`
LIMIT 10;


-- 4.6 Games with the lowest recorded total global sales
-- This identifies the lowest totals in the dataset, not necessarily
-- commercially unsuccessful games.

SELECT
    `Name`,
    ROUND(SUM(Global_Sales), 2) AS total_global_sales
FROM vgsales_stagging2
WHERE `Name` IS NOT NULL
GROUP BY `Name`
ORDER BY total_global_sales ASC, `Name` ASC
LIMIT 5;


-- 4.7 Platform performance

SELECT
    Platform,
    COUNT(DISTINCT `Name`) AS total_games,
    ROUND(SUM(Global_Sales), 2) AS total_global_sales
FROM vgsales_stagging2
WHERE Platform IS NOT NULL
GROUP BY Platform
ORDER BY total_global_sales DESC, Platform
LIMIT 5;


-- 4.8 Genre performance

SELECT
    Genre,
    COUNT(DISTINCT `Name`) AS total_games,
    ROUND(SUM(Global_Sales), 2) AS total_global_sales
FROM vgsales_stagging2
WHERE Genre IS NOT NULL
GROUP BY Genre
ORDER BY total_global_sales DESC, Genre
LIMIT 5;


-- 4.9 Publisher performance

SELECT
    Publisher,
    COUNT(DISTINCT `Name`) AS total_games,
    ROUND(SUM(Global_Sales), 2) AS total_global_sales
FROM vgsales_stagging2
WHERE Publisher IS NOT NULL
GROUP BY Publisher
ORDER BY total_global_sales DESC, Publisher
LIMIT 5;


-- 4.10 Top-selling games by region
-- Sales are aggregated by game title across all platforms.

-- North America

SELECT
    `Name`,
    ROUND(SUM(NA_Sales), 2) AS total_NA_sales
FROM vgsales_stagging2
WHERE `Name` IS NOT NULL
GROUP BY `Name`
ORDER BY total_NA_sales DESC, `Name`
LIMIT 5;

-- Europe

SELECT
    `Name`,
    ROUND(SUM(EU_Sales), 2) AS total_EU_sales
FROM vgsales_stagging2
WHERE `Name` IS NOT NULL
GROUP BY `Name`
ORDER BY total_EU_sales DESC, `Name`
LIMIT 5;

-- Japan

SELECT
    `Name`,
    ROUND(SUM(JP_Sales), 2) AS total_JP_sales
FROM vgsales_stagging2
WHERE `Name` IS NOT NULL
GROUP BY `Name`
ORDER BY total_JP_sales DESC, `Name`
LIMIT 5;

-- Other regions

SELECT
    `Name`,
    ROUND(SUM(Other_Sales), 2) AS total_other_sales
FROM vgsales_stagging2
WHERE `Name` IS NOT NULL
GROUP BY `Name`
ORDER BY total_other_sales DESC, `Name`
LIMIT 5;


-- 4.11 Top global sales by individual game-platform record
-- Unlike the title-level analysis above, each row represents one
-- game on one platform.

SELECT
    `Name`,
    Platform,
    `Year`,
    ROUND(Global_Sales, 2) AS global_sales
FROM vgsales_stagging2
WHERE `Name` IS NOT NULL
  AND Global_Sales IS NOT NULL
  AND `Year` BETWEEN 1980 AND 2016
ORDER BY Global_Sales DESC, `Name`, Platform
LIMIT 10;


-- 4.12 Games available on the most platforms
-- Also reports each game's combined global sales.

WITH game_summary AS (
    SELECT
        `Name`,
        COUNT(DISTINCT Platform) AS total_platforms,
        SUM(Global_Sales) AS total_global_sales
    FROM vgsales_stagging2
    WHERE `Name` IS NOT NULL
    GROUP BY `Name`
)
SELECT
    `Name`,
    total_platforms,
    ROUND(total_global_sales, 2) AS total_global_sales
FROM game_summary
ORDER BY total_platforms DESC, total_global_sales DESC, `Name`
LIMIT 10;
