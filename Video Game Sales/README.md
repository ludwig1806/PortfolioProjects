
# Video Game Sales Analysis

## 1. Project Overview
Briefly describe the project, its objectives, and the business questions this analysis aims to answer.

This project analyzes video game sales data to identify trends and patterns across different platforms, genres, publishers, release years, and geographical regions.

The analysis focuses on understanding market performance and identifying factors associated with successful video game sales.

## 2. Business Questions
This project aims to answer the following questions:

1. How has the number of video game releases changed over the years?
2. Which platforms have generated the highest global sales?
3. Which genres perform best in terms of global sales?
4. Which publishers generate the highest global sales?
5. Which video games have the highest global sales?
6. How do video game sales differ across regions?
7. Which games are available on the most platforms?

## 3. Dataset
- **Dataset:** Video Game Sales
- **Source:** [Insert dataset source]
- **Records:** More than 16,000 records
- **File:** `vgsales.csv`

### Dataset Attributes
Briefly describe the main columns used in the analysis:

| Column | Description |
|---|---|
| Rank | Sales ranking of the game |
| Name | Video game title |
| Platform | Gaming platform |
| Year | Release year |
| Genre | Video game genre |
| Publisher | Game publisher |
| NA_Sales | Sales in North America |
| EU_Sales | Sales in Europe |
| JP_Sales | Sales in Japan |
| Other_Sales | Sales in other regions |
| Global_Sales | Total global sales |

## 4. Tools & Technologies
- **MySQL:** Data cleaning, data validation, and exploratory data analysis.
- **Microsoft Excel:** Data analysis, visualization, and reporting.

## 5. Project Workflow

### 5.1 Data Understanding
- Reviewed the original dataset.
- Examined data structure, columns, and data types.
- Identified missing values, duplicates, and inconsistencies.

### 5.2 Data Cleaning
- Created a staging table to preserve the original dataset.
- Identified and removed duplicate records.
- Standardized text values in Name, Platform, Genre, and Publisher.
- Identified missing values and invalid data.
- Converted Year into an appropriate data type.
- Performed data quality validation after cleaning.

### 5.3 Exploratory Data Analysis (EDA)
The analysis covers:

- Video game releases by year.
- Overall global sales statistics.
- Regional sales contribution.
- Global sales trends by year.
- Top-selling video games.
- Platform performance.
- Genre performance.
- Publisher performance.
- Regional best-selling games.
- Game availability across platforms.

## 6. Key Findings
Present the most important findings from the analysis.

- **Platform Performance:** [Insert key finding]
- **Genre Performance:** [Insert key finding]
- **Publisher Performance:** [Insert key finding]
- **Regional Sales:** [Insert key finding]
- **Sales Trends:** [Insert key finding]

## 7. Data Visualization
Include screenshots of the Excel dashboard and relevant charts.

![Excel Dashboard](images/dashboard.png)

## 8. Repository Structure

Video Game Sales/
├── EXCEL/
│   └── vgsales_analysis.xlsx
├── SQL/
│   └── vgsales_analysis.sql
├── images/
│   └── dashboard.png
├── vgsales.csv
└── README.md

## 9. Conclusion
Summarize the main findings and explain what the analysis reveals about the video game market.

## 10. Future Improvements
- Expand the analysis using Python.
- Develop interactive dashboards using Tableau or Power BI.
- Explore additional factors influencing video game sales.

## 11. Author
**Alexander Ludwig**

- GitHub: https://github.com/ludwig1806
- LinkedIn: https://www.linkedin.com/in/ludwigagu/
