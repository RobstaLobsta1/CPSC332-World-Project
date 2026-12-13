-- CPSC 332 Group 5: Does a wealthy economy mean an affordable life?
-- All 20 project queries. Run schema.sql first.
-- Joins: Queries 1, 5, 9, 13, 16 | Subqueries: 2, 3, 6, 7, 10, 11, 14, 15, 17, 18, 19, 20 | Free choice: 4, 8, 12

USE world;

-- ============================================================
-- North America (Queries 1-4)
-- ============================================================

-- Query 1: Remaining Monthly Income (JOIN)
-- Purpose: Compare city-level affordability by calculating
-- remaining income after rent, groceries, and transportation.

SELECT
    co.Name AS Country,
    ci.Name AS City,
    i.Avg_Monthly_Net_Salary_USD AS Monthly_Salary,
    cl.Avg_Monthly_Rent_USD AS Rent,
    cl.Avg_Grocery_Cost_USD AS Groceries,
    cl.Monthly_Transit_Pass_USD AS Transit,

    ROUND(
        cl.Avg_Monthly_Rent_USD +
        cl.Avg_Grocery_Cost_USD +
        cl.Monthly_Transit_Pass_USD, 2
    ) AS Total_Expenses,

    ROUND(
        i.Avg_Monthly_Net_Salary_USD -
        (cl.Avg_Monthly_Rent_USD +
        cl.Avg_Grocery_Cost_USD +
        cl.Monthly_Transit_Pass_USD), 2
    ) AS Remaining_Income

FROM Country co
JOIN City ci ON co.Code = ci.CountryCode
JOIN IncomeData i ON ci.ID = i.CityID
JOIN CostOfLiving cl ON ci.ID = cl.CityID
    AND i.Year = cl.Year

WHERE i.Year = 2026
    AND i.Avg_Monthly_Net_Salary_USD IS NOT NULL
    AND cl.Avg_Monthly_Rent_USD IS NOT NULL
    AND cl.Avg_Grocery_Cost_USD IS NOT NULL
    AND cl.Monthly_Transit_Pass_USD IS NOT NULL

ORDER BY Remaining_Income DESC;

-- Query 2: High Salaries but Low Affordability (Subquery)
-- Purpose: Identify cities with above-average salaries
-- but below-average remaining income percentages.

SELECT
    co.Name AS Country,
    ci.Name AS City,
    i.Avg_Monthly_Net_Salary_USD AS Salary,

    ROUND(
        100 * (1 -
            (cl.Avg_Monthly_Rent_USD +
             cl.Avg_Grocery_Cost_USD +
             cl.Monthly_Transit_Pass_USD)
            / NULLIF(i.Avg_Monthly_Net_Salary_USD, 0)
        ), 2
    ) AS Remaining_Income_Pct

FROM Country co
JOIN City ci ON co.Code = ci.CountryCode
JOIN IncomeData i ON ci.ID = i.CityID
JOIN CostOfLiving cl ON ci.ID = cl.CityID
    AND i.Year = cl.Year

WHERE i.Year = 2026

AND i.Avg_Monthly_Net_Salary_USD > (
    SELECT AVG(i2.Avg_Monthly_Net_Salary_USD)
    FROM IncomeData i2
    JOIN CostOfLiving cl2
        ON i2.CityID = cl2.CityID
        AND i2.Year = cl2.Year
    WHERE i2.Year = i.Year
        AND i2.Avg_Monthly_Net_Salary_USD > 0
        AND cl2.Avg_Monthly_Rent_USD IS NOT NULL
        AND cl2.Avg_Grocery_Cost_USD IS NOT NULL
        AND cl2.Monthly_Transit_Pass_USD IS NOT NULL
)

AND (
    100 * (1 -
        (cl.Avg_Monthly_Rent_USD +
         cl.Avg_Grocery_Cost_USD +
         cl.Monthly_Transit_Pass_USD)
        / NULLIF(i.Avg_Monthly_Net_Salary_USD, 0)
    )
) < (
    SELECT AVG(
        100 * (1 -
            (cl3.Avg_Monthly_Rent_USD +
             cl3.Avg_Grocery_Cost_USD +
             cl3.Monthly_Transit_Pass_USD)
            / NULLIF(i3.Avg_Monthly_Net_Salary_USD, 0)
        )
    )
    FROM IncomeData i3
    JOIN CostOfLiving cl3
        ON i3.CityID = cl3.CityID
        AND i3.Year = cl3.Year
    WHERE i3.Year = i.Year
        AND i3.Avg_Monthly_Net_Salary_USD > 0
)

ORDER BY Remaining_Income_Pct ASC;

-- Query 3: Economic Prosperity vs. Unemployment (Subquery)
-- Purpose: Identify countries with above-average GDP per capita
-- and above-average unemployment rates.

SELECT
    c.Name AS Country,
    c.Continent,
    e.GDP_Per_Capita_USD,
    e.Unemployment_Rate_Pct

FROM Country c
JOIN EconomicIndicators e
    ON c.Code = e.CountryCode

WHERE e.Year = 2026

AND e.GDP_Per_Capita_USD > (
    SELECT AVG(e2.GDP_Per_Capita_USD)
    FROM EconomicIndicators e2
    JOIN Country c2
        ON e2.CountryCode = c2.Code
    WHERE e2.Year = e.Year
)

AND e.Unemployment_Rate_Pct > (
    SELECT AVG(e3.Unemployment_Rate_Pct)
    FROM EconomicIndicators e3
    JOIN Country c3
        ON e3.CountryCode = c3.Code
    WHERE e3.Year = e.Year
)

ORDER BY e.GDP_Per_Capita_USD DESC;

-- Query 4: Essential Expense Burden (Free Choice)
-- Purpose: Compare the percentage of monthly income
-- spent on rent, groceries, and transportation.

SELECT
    co.Name AS Country,
    ci.Name AS City,

    ROUND(
        cl.Avg_Monthly_Rent_USD /
        i.Avg_Monthly_Net_Salary_USD * 100, 2
    ) AS Rent_Pct,

    ROUND(
        cl.Avg_Grocery_Cost_USD /
        i.Avg_Monthly_Net_Salary_USD * 100, 2
    ) AS Grocery_Pct,

    ROUND(
        cl.Monthly_Transit_Pass_USD /
        i.Avg_Monthly_Net_Salary_USD * 100, 2
    ) AS Transit_Pct,

    ROUND(
        (cl.Avg_Monthly_Rent_USD +
         cl.Avg_Grocery_Cost_USD +
         cl.Monthly_Transit_Pass_USD) /
        i.Avg_Monthly_Net_Salary_USD * 100, 2
    ) AS Total_Expense_Pct

FROM Country co
JOIN City ci ON co.Code = ci.CountryCode
JOIN IncomeData i ON ci.ID = i.CityID
JOIN CostOfLiving cl ON ci.ID = cl.CityID
    AND i.Year = cl.Year

WHERE i.Year = 2026
    AND i.Avg_Monthly_Net_Salary_USD > 0
    AND cl.Avg_Monthly_Rent_USD IS NOT NULL
    AND cl.Avg_Grocery_Cost_USD IS NOT NULL
    AND cl.Monthly_Transit_Pass_USD IS NOT NULL

ORDER BY Total_Expense_Pct DESC;

-- ============================================================
-- South America (Queries 5-8)
-- ============================================================

-- Query 5: Does the size of a city relate to rent & salary? (JOIN)
-- Purpose: Compare "population bands" with their average rent & salary.
-- The population bands are created by grouping cities together by their
-- population values in the World dataset.

SELECT
    co.Continent,
    CASE
        WHEN ci.Population < 500000 THEN 'Small (<500k)'
        WHEN ci.Population < 2000000 THEN 'Medium (500k–2m)'
        ELSE 'Large (2m+)'
    END AS population_band,
    COUNT(DISTINCT ci.ID) AS cities,
    ROUND(AVG(i.Avg_Monthly_Net_Salary_USD), 2) AS avg_monthly_salary,
    ROUND(AVG(c.Avg_Monthly_Rent_USD), 2) AS avg_rent,
    ROUND(AVG(c.Avg_Grocery_Cost_USD), 2) AS avg_groceries
FROM City AS ci
JOIN Country AS co
    ON co.Code = ci.CountryCode
JOIN IncomeData AS i
    ON i.CityID = ci.ID
   AND i.Year = 2026
JOIN CostOfLiving AS c
    ON c.CityID = ci.ID
   AND c.Year = i.Year
WHERE ci.Population IS NOT NULL
  AND i.Avg_Monthly_Net_Salary_USD IS NOT NULL
  AND c.Avg_Monthly_Rent_USD IS NOT NULL
GROUP BY co.Continent, population_band
ORDER BY co.Continent, MIN(ci.Population);

-- Query 6: Countries with no language records (Subquery)
-- Purpose: Use a NOT EXISTS subquery to show gaps in the
-- data where there is no language records.

SELECT
    co.Code,
    co.Name,
    co.Continent
FROM Country AS co
WHERE NOT EXISTS (
    SELECT 1
    FROM CountryLanguage AS cl
    WHERE cl.CountryCode = co.Code
)
ORDER BY co.Continent, co.Name;

-- Query 7: Cities that are larger than their country's average city (Subquery)
-- Purpose: A correlated subquery that uses population data.

SELECT
    co.Name AS country,
    ci.Name AS city,
    ci.Population AS city_population,
    ROUND((
        SELECT AVG(ci2.Population)
        FROM City AS ci2
        WHERE ci2.CountryCode = ci.CountryCode
          AND ci2.Population IS NOT NULL
    ), 0) AS country_avg_listed_city_population
FROM City AS ci
JOIN Country AS co
    ON co.Code = ci.CountryCode
WHERE ci.Population IS NOT NULL
  AND ci.Population > (
      SELECT AVG(ci2.Population)
      FROM City AS ci2
      WHERE ci2.CountryCode = ci.CountryCode
        AND ci2.Population IS NOT NULL
  )
ORDER BY co.Name, ci.Population DESC;

-- Query 8: How do city salaries vary within each country? (Free Choice)
-- Purpose: For each country, the query shows the number of cities, average/lowest/highest
-- salary, and salary range. salary_variation_pct measures the spread relative to the average.
-- Higher means salaries vary more between the sampled cities. The results are sorted from
-- highest variation to lowest.

SELECT
    co.Continent,
    co.Name AS country,
    COUNT(DISTINCT ci.ID) AS cities_in_sample,
    ROUND(AVG(i.Avg_Monthly_Net_Salary_USD), 2) AS average_city_salary,
    ROUND(MIN(i.Avg_Monthly_Net_Salary_USD), 2) AS lowest_city_salary,
    ROUND(MAX(i.Avg_Monthly_Net_Salary_USD), 2) AS highest_city_salary,
    ROUND(
        MAX(i.Avg_Monthly_Net_Salary_USD)
        - MIN(i.Avg_Monthly_Net_Salary_USD),
        2
    ) AS salary_range,
    ROUND(
        100.0 * STDDEV_POP(i.Avg_Monthly_Net_Salary_USD)
        / NULLIF(AVG(i.Avg_Monthly_Net_Salary_USD), 0),
        1
    ) AS salary_variation_pct
FROM Country AS co
JOIN City AS ci
    ON ci.CountryCode = co.Code
JOIN IncomeData AS i
    ON i.CityID = ci.ID
WHERE i.Year = 2026
  AND i.Avg_Monthly_Net_Salary_USD > 0
GROUP BY co.Code, co.Name, co.Continent
HAVING COUNT(DISTINCT ci.ID) >= 3
ORDER BY salary_variation_pct DESC;

-- ============================================================
-- Africa (Queries 9-12)
-- ============================================================

-- Query 9: City Salaries vs. GDP per Capita (JOIN)
-- Purpose: Compare each country's average yearly city salary
-- with its GDP per capita.

SELECT
    co.Continent,
    co.Name AS Country,
    COUNT(*) AS Cities,
    ROUND(AVG(i.Avg_Monthly_Net_Salary_USD) * 12, 2) AS Avg_Yearly_Salary,
    e.GDP_Per_Capita_USD,

    ROUND(
        AVG(i.Avg_Monthly_Net_Salary_USD) * 12 /
        e.GDP_Per_Capita_USD * 100, 2
    ) AS Salary_Pct_Of_GDP

FROM Country co
JOIN EconomicIndicators e ON co.Code = e.CountryCode
JOIN City ci ON co.Code = ci.CountryCode
JOIN IncomeData i ON ci.ID = i.CityID

WHERE i.Year = 2026
    AND i.Avg_Monthly_Net_Salary_USD IS NOT NULL

GROUP BY co.Continent, co.Name, e.Year, e.GDP_Per_Capita_USD

ORDER BY Salary_Pct_Of_GDP DESC;

-- Query 10: Highest Paying City per Country (Subquery)
-- Purpose: Find the city with the highest salary in each country
-- and check whether it is the capital.

SELECT
    co.Name AS Country,
    ci.Name AS City,
    i.Avg_Monthly_Net_Salary_USD AS Salary,

    CASE
        WHEN co.Capital = ci.ID THEN 'Yes'
        ELSE 'No'
    END AS Is_Capital

FROM Country co
JOIN City ci ON co.Code = ci.CountryCode
JOIN IncomeData i ON ci.ID = i.CityID

WHERE i.Year = 2026

AND i.Avg_Monthly_Net_Salary_USD = (
    SELECT MAX(i2.Avg_Monthly_Net_Salary_USD)
    FROM IncomeData i2
    JOIN City ci2 ON i2.CityID = ci2.ID
    WHERE ci2.CountryCode = co.Code
        AND i2.Year = i.Year
)

ORDER BY Salary DESC;

-- Query 11: Grocery Cost in High Inflation Countries (Subquery)
-- Purpose: List cities in countries with above-average inflation
-- and show how much of the salary goes to groceries.

SELECT
    co.Name AS Country,
    e.Inflation_Rate_Pct,
    ci.Name AS City,
    i.Avg_Monthly_Net_Salary_USD AS Salary,
    cl.Avg_Grocery_Cost_USD AS Groceries,

    ROUND(
        cl.Avg_Grocery_Cost_USD /
        i.Avg_Monthly_Net_Salary_USD * 100, 2
    ) AS Grocery_Pct_Of_Salary

FROM Country co
JOIN EconomicIndicators e ON co.Code = e.CountryCode
JOIN City ci ON co.Code = ci.CountryCode
JOIN IncomeData i ON ci.ID = i.CityID
JOIN CostOfLiving cl ON ci.ID = cl.CityID
    AND i.Year = cl.Year

WHERE i.Year = 2026
    AND i.Avg_Monthly_Net_Salary_USD > 0
    AND cl.Avg_Grocery_Cost_USD IS NOT NULL

AND e.Inflation_Rate_Pct > (
    SELECT AVG(e2.Inflation_Rate_Pct)
    FROM EconomicIndicators e2
    JOIN Country co2 ON e2.CountryCode = co2.Code
)

ORDER BY Grocery_Pct_Of_Salary DESC;

-- Query 12: Main Language and GDP per Capita (Free Choice)
-- Purpose: Group countries by their most spoken language
-- and compare GDP per capita and unemployment.

SELECT
    l.Language AS Main_Language,
    COUNT(DISTINCT co.Code) AS Countries,
    GROUP_CONCAT(DISTINCT co.Name ORDER BY co.Name SEPARATOR ', ') AS Country_List,
    ROUND(AVG(e.GDP_Per_Capita_USD), 2) AS Avg_GDP_Per_Capita,
    ROUND(AVG(e.Unemployment_Rate_Pct), 2) AS Avg_Unemployment_Pct

FROM Country co
JOIN CountryLanguage l ON co.Code = l.CountryCode
JOIN EconomicIndicators e ON co.Code = e.CountryCode

WHERE l.Percentage = (
    SELECT MAX(l2.Percentage)
    FROM CountryLanguage l2
    WHERE l2.CountryCode = co.Code
)

GROUP BY l.Language

ORDER BY Avg_GDP_Per_Capita DESC;

-- ============================================================
-- Asia (Queries 13-16)
-- ============================================================

-- Query 13: Leftover Money after expenses
--Purpose: show the salary, rent, groceries and how much they have left.
SELECT
    Country.Name AS Country,
    City.Name AS City,
    IncomeData.Avg_Monthly_Net_Salary_USD AS Salary,
    CostOfLiving.Avg_Monthly_Rent_USD AS Rent,
    CostOfLiving.Avg_Grocery_Cost_USD AS Groceries,
    IncomeData.Avg_Monthly_Net_Salary_USD - (CostOfLiving.Avg_Monthly_Rent_USD + CostOfLiving.Avg_Grocery_Cost_USD) AS Leftover_Money
FROM Country
JOIN City
    ON Country.Code = City.CountryCode
JOIN IncomeData
    ON City.ID = IncomeData.CityID
JOIN CostOfLiving
    ON City.ID = CostOfLiving.CityID
WHERE IncomeData.Year = 2026
    AND CostOfLiving.Year = 2026
ORDER BY Leftover_Money DESC;

-- Query 14: Higher rate than average
--Purpose: show cities with higher rent than the average
SELECT
    City.Name AS City,
    CostOfLiving.Avg_Monthly_Rent_USD AS Monthly_Rent
FROM City
JOIN CostOfLiving
    ON City.ID = CostOfLiving.CityID
WHERE CostOfLiving.Year = 2026
    AND CostOfLiving.Avg_Monthly_Rent_USD > (
        SELECT AVG(Avg_Monthly_Rent_USD)
        FROM CostOfLiving
        WHERE Year = 2026
    )
ORDER BY Monthly_Rent DESC;

-- Query 15: Unemployment rate vs Salary
--show the salaries of cities with high unemployment rate from the average

SELECT
    Country.Name AS Country,
    City.Name AS City,
    IncomeData.Avg_Monthly_Net_Salary_USD AS Monthly_Salary
FROM Country
JOIN City
    ON Country.Code = City.CountryCode
JOIN IncomeData
    ON City.ID = IncomeData.CityID
WHERE IncomeData.Year = 2026
    AND Country.Code IN (
        SELECT CountryCode
        FROM EconomicIndicators
        WHERE Year = 2026
            AND Unemployment_Rate_Pct > (
                SELECT AVG(Unemployment_Rate_Pct)
                FROM EconomicIndicators
                WHERE Year = 2026
            )
    )
ORDER BY Monthly_Salary DESC;

-- Query 16: Transit sorting with population and salary
--show the city transit expenditure alongside their population and salary.

SELECT
    Country.Name AS Country,
    City.Name AS City,
    City.Population,
    IncomeData.Avg_Monthly_Net_Salary_USD AS Salary,
    CostOfLiving.Monthly_Transit_Pass_USD AS Transit_Pass
FROM Country
JOIN City
    ON Country.Code = City.CountryCode
JOIN IncomeData
    ON City.ID = IncomeData.CityID
JOIN CostOfLiving
    ON City.ID = CostOfLiving.CityID
WHERE IncomeData.Year = 2026
    AND CostOfLiving.Year = 2026
    AND CostOfLiving.Monthly_Transit_Pass_USD IS NOT NULL
ORDER BY Transit_Pass ASC;

-- ============================================================
-- Cross-regional (Queries 17-20)
-- ============================================================

-- These compare all four regions at once, using the same 2026 city data as the regional files.

-- Query 17: Is the capital the hardest place to afford? (Subquery)
-- Purpose: For each country whose capital is in the sample, compare the capital's
-- remaining monthly income with the average of the other sampled cities in that country.
-- A negative Capital_Gap means the capital leaves people with less money than the rest of the country.

SELECT
    Country,
    Capital_City,
    Capital_Remaining,
    Other_Cities_Avg_Remaining,
    ROUND(Capital_Remaining - Other_Cities_Avg_Remaining, 2) AS Capital_Gap
FROM (
    SELECT
        co.Name AS Country,
        cap.Name AS Capital_City,
        ROUND(
            i.Avg_Monthly_Net_Salary_USD -
            (cl.Avg_Monthly_Rent_USD +
             cl.Avg_Grocery_Cost_USD +
             cl.Monthly_Transit_Pass_USD), 2
        ) AS Capital_Remaining,
        (
            SELECT ROUND(AVG(
                i2.Avg_Monthly_Net_Salary_USD -
                (cl2.Avg_Monthly_Rent_USD +
                 cl2.Avg_Grocery_Cost_USD +
                 cl2.Monthly_Transit_Pass_USD)), 2)
            FROM City ci2
            JOIN IncomeData i2 ON i2.CityID = ci2.ID
            JOIN CostOfLiving cl2 ON cl2.CityID = ci2.ID
                AND cl2.Year = i2.Year
            WHERE ci2.CountryCode = co.Code
                AND ci2.ID <> co.Capital
                AND i2.Year = 2026
        ) AS Other_Cities_Avg_Remaining
    FROM Country co
    JOIN City cap ON cap.ID = co.Capital
    JOIN IncomeData i ON i.CityID = cap.ID
        AND i.Year = 2026
    JOIN CostOfLiving cl ON cl.CityID = cap.ID
        AND cl.Year = i.Year
    WHERE cl.Avg_Monthly_Rent_USD IS NOT NULL
        AND cl.Avg_Grocery_Cost_USD IS NOT NULL
        AND cl.Monthly_Transit_Pass_USD IS NOT NULL
) AS capital_comparison
WHERE Other_Cities_Avg_Remaining IS NOT NULL
ORDER BY Capital_Gap ASC;

-- Query 18: Which sampled cities are missing budget data? (Subquery)
-- Purpose: Data-quality check. Lists cities that have a 2026 salary record but no complete
-- cost-of-living record for the same year, so the team can explain why they drop out of the
-- affordability analysis.

SELECT
    co.Continent,
    co.Name AS Country,
    ci.Name AS City,
    i.Avg_Monthly_Net_Salary_USD AS Salary,
    CASE
        WHEN NOT EXISTS (
            SELECT 1
            FROM CostOfLiving cl0
            WHERE cl0.CityID = i.CityID
                AND cl0.Year = i.Year
        ) THEN 'No cost-of-living record'
        ELSE 'Cost record has missing values'
    END AS Issue
FROM IncomeData i
JOIN City ci ON ci.ID = i.CityID
JOIN Country co ON co.Code = ci.CountryCode
WHERE i.Year = 2026
    AND NOT EXISTS (
        SELECT 1
        FROM CostOfLiving cl
        WHERE cl.CityID = i.CityID
            AND cl.Year = i.Year
            AND cl.Avg_Monthly_Rent_USD IS NOT NULL
            AND cl.Avg_Grocery_Cost_USD IS NOT NULL
            AND cl.Monthly_Transit_Pass_USD IS NOT NULL
    )
ORDER BY co.Continent, co.Name, ci.Name;

-- Query 19: Wealth rank vs. affordability rank (Subquery)
-- Purpose: Rank countries twice, once by GDP per capita and once by the average remaining
-- monthly income of their sampled cities. A positive Rank_Gap means a country is less
-- affordable than its wealth suggests; a negative gap means it is more affordable.

SELECT
    Country,
    GDP_Per_Capita_USD,
    Avg_Remaining_Income,
    RANK() OVER (ORDER BY GDP_Per_Capita_USD DESC) AS GDP_Rank,
    RANK() OVER (ORDER BY Avg_Remaining_Income DESC) AS Affordability_Rank,
    CAST(RANK() OVER (ORDER BY Avg_Remaining_Income DESC) AS SIGNED)
        - CAST(RANK() OVER (ORDER BY GDP_Per_Capita_USD DESC) AS SIGNED) AS Rank_Gap
FROM (
    SELECT
        co.Name AS Country,
        e.GDP_Per_Capita_USD,
        ROUND(AVG(
            i.Avg_Monthly_Net_Salary_USD -
            (cl.Avg_Monthly_Rent_USD +
             cl.Avg_Grocery_Cost_USD +
             cl.Monthly_Transit_Pass_USD)), 2) AS Avg_Remaining_Income
    FROM Country co
    JOIN EconomicIndicators e ON e.CountryCode = co.Code
        AND e.Year = 2026
    JOIN City ci ON ci.CountryCode = co.Code
    JOIN IncomeData i ON i.CityID = ci.ID
        AND i.Year = e.Year
    JOIN CostOfLiving cl ON cl.CityID = ci.ID
        AND cl.Year = i.Year
    WHERE cl.Avg_Monthly_Rent_USD IS NOT NULL
        AND cl.Avg_Grocery_Cost_USD IS NOT NULL
        AND cl.Monthly_Transit_Pass_USD IS NOT NULL
    GROUP BY co.Code, co.Name, e.GDP_Per_Capita_USD
) AS country_budgets
ORDER BY ABS(Rank_Gap) DESC, GDP_Rank;

-- Query 20: Long life expectancy, tight budgets (Subquery)
-- Purpose: Find sampled countries with above-average life expectancy (World table data)
-- that still have at least one city where measured costs exceed salary, and count how many.

SELECT
    co.Name AS Country,
    co.Continent,
    co.LifeExpectancy,
    (
        SELECT COUNT(*)
        FROM City ci
        JOIN IncomeData i ON i.CityID = ci.ID
        JOIN CostOfLiving cl ON cl.CityID = ci.ID
            AND cl.Year = i.Year
        WHERE ci.CountryCode = co.Code
            AND i.Year = 2026
            AND i.Avg_Monthly_Net_Salary_USD <
                (cl.Avg_Monthly_Rent_USD +
                 cl.Avg_Grocery_Cost_USD +
                 cl.Monthly_Transit_Pass_USD)
    ) AS Shortfall_Cities
FROM Country co
WHERE co.LifeExpectancy > (
        SELECT AVG(c2.LifeExpectancy)
        FROM Country c2
        WHERE c2.Code IN (SELECT CountryCode FROM EconomicIndicators)
    )
    AND EXISTS (
        SELECT 1
        FROM City ci
        JOIN IncomeData i ON i.CityID = ci.ID
        JOIN CostOfLiving cl ON cl.CityID = ci.ID
            AND cl.Year = i.Year
        WHERE ci.CountryCode = co.Code
            AND i.Year = 2026
            AND i.Avg_Monthly_Net_Salary_USD <
                (cl.Avg_Monthly_Rent_USD +
                 cl.Avg_Grocery_Cost_USD +
                 cl.Monthly_Transit_Pass_USD)
    )
ORDER BY Shortfall_Cities DESC, co.LifeExpectancy DESC;
