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
