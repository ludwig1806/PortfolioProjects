SELECT * FROM vgsales;


-- Data Cleaning
CREATE TABLE vgsales_stagging
LIKE vgsales;

SELECT * 
FROM vgsales_stagging;

INSERT INTO vgsales_stagging
SELECT *
FROM vgsales;

-- 1. Remove Duplicates

SELECT *, 
ROW_NUMBER() OVER (
PARTITION BY `Name`, Platform, `Year`, Genre, Publisher, NA_sales, EU_sales, JP_sales, Other_sales, Global_sales ORDER BY `Rank`)  AS row_num
FROM vgsales_stagging;

WITH duplicate_cte AS
(
SELECT *, 
ROW_NUMBER() OVER (
PARTITION BY `Name`, Platform, `Year`, Genre, Publisher, NA_sales, EU_sales, JP_sales, Other_sales, Global_sales ORDER BY `Rank`)  AS row_num
FROM vgsales_stagging
)
SELECT *
FROM duplicate_cte
WHERE row_num >1;

SELECT * 
FROM vgsales_stagging
WHERE `Name` LIKE '%Wii de Asobu: Metroid Prime%';

CREATE TABLE `vgsales_stagging2` (
  `Rank` int DEFAULT NULL,
  `Name` text,
  `Platform` text,
  `Year` text,
  `Genre` text,
  `Publisher` text,
  `NA_Sales` double DEFAULT NULL,
  `EU_Sales` double DEFAULT NULL,
  `JP_Sales` double DEFAULT NULL,
  `Other_Sales` double DEFAULT NULL,
  `Global_Sales` double DEFAULT NULL,
  `row_num` INT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

SELECT * 
FROM vgsales_stagging2;

INSERT INTO vgsales_stagging2
SELECT *, 
ROW_NUMBER() OVER (
PARTITION BY `Name`, Platform, `Year`, Genre, Publisher, NA_sales, EU_sales, JP_sales, Other_sales, Global_sales ORDER BY `Rank`)  AS row_num
FROM vgsales_stagging;

DELETE
FROM vgsales_stagging2
WHERE row_num>1;

-- Validate duplicate removal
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

-- Check total records after duplicate removal
SELECT COUNT(*) AS total_records
FROM vgsales_stagging2;

-- Standardizing data

SELECT *
FROM vgsales_stagging2;

SELECT `Name`, COUNT(*) AS total
FROM vgsales_stagging2
GROUP BY `Name`
ORDER BY total DESC;

UPDATE vgsales_stagging2
SET 
  `Name` = TRIM(`Name`);

SELECT Platform, COUNT(Platform)
FROM vgsales_stagging2
GROUP BY Platform;

UPDATE vgsales_stagging2
SET Platform = TRIM(Platform),
Platform = lower(Platform);

SELECT COUNT(*) AS invalid_year_count
FROM vgsales_stagging2
WHERE year REGEXP '[^0-9]'
   OR year IS NULL
   OR year = '';

UPDATE vgsales_stagging2
SET `Year` = NULL
WHERE `Year` REGEXP '[^0-9]'
   OR `Year` = ''
;

-- Check remaining invalid Year values
-- Expected result: 0

SELECT COUNT(*) AS remaining_invalid_year
FROM vgsales_stagging2
WHERE `Year` IS NOT NULL
  AND TRIM(`Year`) <> ''
  AND `Year` REGEXP '[^0-9]';


-- Check missing Year values
-- Expected result: 270

SELECT COUNT(*) AS missing_year
FROM vgsales_stagging2
WHERE `Year` IS NULL
   OR TRIM(`Year`) = '';

SELECT DISTINCT year
FROM vgsales_stagging2
ORDER BY year;

UPDATE vgsales_stagging2
SET Genre = TRIM(Genre),
Genre = lower(Genre);

SELECT DISTINCT(Publisher)
FROM vgsales_stagging2;

-- Standardizing Publisher
UPDATE vgsales_stagging2
SET publisher = TRIM(publisher),
publisher = LOWER(publisher);

-- Treat placeholder Publisher values as missing
UPDATE vgsales_stagging2
SET Publisher = NULL
WHERE Publisher IN ('n/a', 'unknown');

-- Check missing Genre and Publisher
SELECT
    SUM(CASE WHEN Genre IS NULL OR TRIM(Genre) = '' THEN 1 ELSE 0 END) AS missing_genre,
    SUM(CASE WHEN Publisher IS NULL OR TRIM(Publisher) = '' THEN 1 ELSE 0 END) AS missing_publisher
FROM vgsales_stagging2;

-- Check standardized Genre
SELECT DISTINCT Genre
FROM vgsales_stagging2
ORDER BY Genre;

-- Check standardized Publisher
SELECT DISTINCT Publisher
FROM vgsales_stagging2
ORDER BY Publisher;

-- Check missing Name and Platform
SELECT
    SUM(CASE WHEN Name IS NULL OR TRIM(Name) = '' THEN 1 ELSE 0 END) AS missing_name,
    SUM(CASE WHEN Platform IS NULL OR TRIM(Platform) = '' THEN 1 ELSE 0 END) AS missing_platform
FROM vgsales_stagging2;

-- Display rows with missing Name or Platform
SELECT *
FROM vgsales_stagging2
WHERE Name IS NULL
    OR TRIM(Name) = ''
    OR Platform IS NULL
    OR TRIM(Platform) = ''
;

-- Check missing values in Sales columns
SELECT
    SUM(CASE WHEN NA_Sales IS NULL THEN 1 ELSE 0 END) AS missing_NA,
    SUM(CASE WHEN EU_Sales IS NULL THEN 1 ELSE 0 END) AS missing_EU,
    SUM(CASE WHEN JP_Sales IS NULL THEN 1 ELSE 0 END) AS missing_JP,
    SUM(CASE WHEN Other_Sales IS NULL THEN 1 ELSE 0 END) AS missing_Other,
    SUM(CASE WHEN Global_Sales IS NULL THEN 1 ELSE 0 END) AS missing_Global
FROM vgsales_stagging2;


-- Check negative Sales values
SELECT *
FROM vgsales_stagging2
WHERE NA_Sales < 0
    OR EU_Sales < 0
    OR JP_Sales < 0
    OR Other_Sales < 0
    OR Global_Sales < 0;


-- Check regional sales consistency
SELECT
    Name,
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
WHERE ROUND(ABS(
    Global_Sales -
    (NA_Sales + EU_Sales + JP_Sales + Other_Sales)
), 2) > 0.01;

-- Check cleaned dataset
SELECT *
FROM vgsales_stagging2;

SELECT DISTINCT year
FROM vgsales_stagging2
ORDER BY year;

-- Convert Year to Integer
ALTER TABLE vgsales_stagging2
MODIFY year INT;

-- Remove helper column
ALTER TABLE vgsales_stagging2
DROP COLUMN row_num;

-- Final cleaned dataset
SELECT *
FROM vgsales_stagging2;

-- Final record count
SELECT COUNT(*) AS total_cleaned_records
FROM vgsales_stagging2;

-- Check final table structure
DESCRIBE vgsales_stagging2;

-- Years with the most game
SELECT `year`,
	COUNT(*) AS frequency,
	ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS persentase
FROM vgsales_stagging2
WHERE Year IS NOT NULL
GROUP BY Year
ORDER BY frequency DESC
LIMIT 5;

-- Years with the least game
SELECT `year`,
	COUNT(*) AS frequency,
	ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS persentase
FROM vgsales_stagging2
WHERE Year IS NOT NULL
GROUP BY Year
ORDER BY frequency ASC
LIMIT 5;

-- Statistic
SELECT
    AVG(NA_Sales) AS avg_NA,
    AVG(EU_Sales) AS avg_EU,
    AVG(JP_Sales) AS avg_JP,
    AVG(Other_Sales) AS avg_Other,
    AVG(Global_Sales) AS avg_Global,
    MIN(Global_Sales) AS min_Global,
    MAX(Global_Sales) AS max_Global,
    stddev(Global_Sales) AS std_Global
FROM vgsales_stagging2;

-- Percentage Contribution Regional
SELECT 
    Name,
    NA_Sales / NULLIF(Global_Sales, 0) * 100 AS pct_NA,
    EU_Sales / NULLIF(Global_Sales, 0) * 100 AS pct_EU,
    JP_Sales /  NULLIF(Global_Sales, 0) * 100 AS pct_JP,
    Other_Sales / NULLIF(Global_Sales, 0) * 100 AS pct_Other
FROM vgsales_stagging2;

-- Aggregation Sales per Year
SELECT Year, 
       SUM(NA_Sales) AS total_NA,
       SUM(EU_Sales) AS total_EU,
       SUM(JP_Sales) AS total_JP,
       SUM(Other_Sales) AS total_Other,
       SUM(Global_Sales) AS total_Global
FROM vgsales_stagging2
WHERE Year IS NOT NULL
GROUP BY Year
ORDER BY Year;

-- Top Games by Sales
WITH game_sales AS (
    SELECT
        Name,
        SUM(Global_Sales) AS total_global_sales
    FROM vgsales_stagging2
    WHERE Name IS NOT NULL
    GROUP BY Name
)
SELECT
    Name,
    ROUND(total_global_sales, 2) AS total_global_sales,
    ROUND(
        100.0 * total_global_sales /
        NULLIF(SUM(total_global_sales) OVER (), 0),
        2
    ) AS sales_percentage
FROM game_sales
ORDER BY total_global_sales DESC
LIMIT 10;

-- Least Games by Sales
SELECT
    Name,
    ROUND(SUM(Global_Sales), 2) AS total_global_sales
FROM vgsales_stagging2
WHERE Name IS NOT NULL
GROUP BY Name
ORDER BY total_global_sales ASC
LIMIT 5;

-- Top Platform
SELECT
    Platform,
    COUNT(DISTINCT Name) AS total_games,
    ROUND(SUM(Global_Sales), 2) AS total_global_sales
FROM vgsales_stagging2
WHERE Platform IS NOT NULL
GROUP BY Platform
ORDER BY total_global_sales DESC
LIMIT 5;

-- Top Genre
SELECT
    Genre,
    COUNT(DISTINCT Name) AS total_games,
    ROUND(SUM(Global_Sales), 2) AS total_global_sales
FROM vgsales_stagging2
WHERE Genre IS NOT NULL
GROUP BY Genre
ORDER BY total_global_sales DESC
LIMIT 5;

-- Top Publisher
SELECT
    Publisher,
    COUNT(DISTINCT Name) AS total_games,
    ROUND(SUM(Global_Sales), 2) AS total_global_sales
FROM vgsales_stagging2
WHERE Publisher IS NOT NULL
GROUP BY Publisher
ORDER BY total_global_sales DESC
LIMIT 5;

-- Top Games per Region
SELECT
    Name,
    ROUND(SUM(NA_Sales), 2) AS total_NA_sales
FROM vgsales_stagging2
WHERE Name IS NOT NULL
GROUP BY Name
ORDER BY total_NA_sales DESC
LIMIT 5;

SELECT
    Name,
    ROUND(SUM(EU_Sales), 2) AS total_EU_sales
FROM vgsales_stagging2
WHERE Name IS NOT NULL
GROUP BY Name
ORDER BY total_EU_sales DESC
LIMIT 5;

SELECT
    Name,
    ROUND(SUM(JP_Sales), 2) AS total_JP_sales
FROM vgsales_stagging2
WHERE Name IS NOT NULL
GROUP BY Name
ORDER BY total_JP_sales DESC
LIMIT 5;

SELECT
    Name,
    ROUND(SUM(Other_Sales), 2) AS total_other_sales
FROM vgsales_stagging2
WHERE Name IS NOT NULL
GROUP BY Name
ORDER BY total_other_sales DESC
LIMIT 5;

-- Top Global Sales (1980-2016)
SELECT
    Name,
    Platform,
    Year,
    ROUND(Global_Sales, 2) AS global_sales
FROM vgsales_stagging2
WHERE Name IS NOT NULL
    AND Global_Sales IS NOT NULL
    AND YEAR BETWEEN 1980 AND 2016
ORDER BY Global_Sales DESC
LIMIT 10;

WITH game_summary AS (
    SELECT
        Name,
        COUNT(DISTINCT Platform) AS total_platforms,
        SUM(Global_Sales) AS total_global_sales
    FROM vgsales_stagging2
    WHERE Name IS NOT NULL
    GROUP BY Name
)
SELECT
    Name,
    total_platforms,
    ROUND(total_global_sales, 2) AS total_global_sales
FROM game_summary
ORDER BY total_global_sales DESC
LIMIT 10;

-- Games available on the most platforms
SELECT
    Name,
    COUNT(DISTINCT Platform) AS total_platforms,
    ROUND(SUM(Global_Sales), 2) AS total_global_sales
FROM vgsales_stagging2
WHERE Name IS NOT NULL
GROUP BY Name
ORDER BY total_platforms DESC, total_global_sales DESC
LIMIT 10;
