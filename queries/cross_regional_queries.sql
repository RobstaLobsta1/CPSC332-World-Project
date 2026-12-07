-- Cross-regional queries (Queries 17-20)
-- These compare all four regions at once, using the same 2026 city data as the regional files.

USE world;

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
    RANK() OVER (ORDER BY Avg_Remaining_Income DESC)
        - RANK() OVER (ORDER BY GDP_Per_Capita_USD DESC) AS Rank_Gap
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
