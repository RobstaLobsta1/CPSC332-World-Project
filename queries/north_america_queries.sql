-- Query 1: Remaining Monthly Income (JOIN)
-- Purpose: Compare city-level affordability by calculating
-- remaining income after rent, groceries, and transportation.

USE world;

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
