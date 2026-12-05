USE world;


--Query 1: Leftover Money after expenses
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



--Query 2: Higher rate than average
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



--Query 3: Unemployment rate vs Salary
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


--Query 4: Transit sorting with population and salary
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
