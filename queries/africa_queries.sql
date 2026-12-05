-- Query 1: City Salaries vs. GDP per Capita (JOIN)
-- Purpose: Compare each country's average yearly city salary
-- with its GDP per capita.

USE world;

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

-- Query 2: Highest Paying City per Country (Subquery)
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

-- Query 3: Grocery Cost in High Inflation Countries (Subquery)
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

-- Query 4: Main Language and GDP per Capita (Free Choice)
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
