-- Query 1: Does the size of a city relate to rent & salary? (JOIN)
-- Purpose: Compare "population bands" with their average rent & salary.
-- The population bands are created by grouping cities together by their
-- population values in the World dataset.

USE world;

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

-- Query 2: Countries with no language records (Subquery)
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

-- Query 3: Cities that are larger than their country's average city (Subquery)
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

-- Query 4: How do city salaries vary within each country? (Free Choice)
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
