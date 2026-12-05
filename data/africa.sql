-- africa
-- countries: world bank. cities: numbeo. null = not listed
USE world;

START TRANSACTION;

DELETE FROM EconomicIndicators
WHERE Year = 2026
  AND CountryCode IN ('EGY', 'ZAF', 'NGA', 'KEN', 'MAR');

DELETE FROM CostOfLiving
WHERE Year = 2026
  AND CityID IN (
      608, 609, 610, 612,
      712, 714, 718, 716, 715,
      2741, 2754, 2742, 2748,
      1881, 1882, 1883,
      2485, 2486, 2487, 2489, 2496
  );

DELETE FROM IncomeData
WHERE Year = 2026
  AND CityID IN (
      608, 609, 610, 612,
      712, 714, 718, 716, 715,
      2741, 2754, 2742, 2748,
      1881, 1882, 1883,
      2485, 2486, 2487, 2489, 2496
  );

-- Table 1: Economic Indicators
INSERT INTO EconomicIndicators (CountryCode, Year, GDP_Per_Capita_USD, Unemployment_Rate_Pct, Inflation_Rate_Pct) VALUES
    ('EGY', 2026, 3085.81, 6.78, 14.07),
    ('ZAF', 2026, 6597.71, 32.39, 3.21),
    ('NGA', 2026, 1224.25, 3.06, 23.01),
    ('KEN', 2026, 2362.86, 5.45, 4.07),
    ('MAR', 2026, 4672.47, 9.00, 0.70);

-- cities in order:
-- Egypt: Cairo, Alexandria, Giza, Port Said
-- South Africa: Cape Town, Johannesburg, Durban, Pretoria, Port Elizabeth
-- Nigeria: Lagos, Abuja, Ibadan, Port Harcourt
-- Kenya: Nairobi, Mombasa, Kisumu
-- Morocco: Casablanca, Rabat, Marrakech, Tanger, Agadir

-- Table 2: Cost of Living
INSERT INTO CostOfLiving (CityID, Year, Avg_Monthly_Rent_USD, Avg_Grocery_Cost_USD, Monthly_Transit_Pass_USD) VALUES
    (608, 2026, 231.50, 132.73, 8.36),
    (609, 2026, 140.36, 125.87, 11.15),
    (610, 2026, 126.94, 125.64, 8.21),
    (612, 2026, NULL, 117.36, 2.23),
    (712, 2026, 997.94, 219.84, 57.60),
    (714, 2026, 451.29, 210.47, 86.40),
    (718, 2026, 381.83, 190.08, 20.74),
    (716, 2026, 412.57, 190.02, 170.21),
    (715, 2026, 333.80, 202.62, 34.85),
    (2741, 2026, 901.80, 158.75, 21.31),
    (2754, 2026, 1091.24, 236.17, 32.06),
    (2742, 2026, 121.66, 95.06, NULL),
    (2748, 2026, 147.47, NULL, NULL),
    (1881, 2026, 424.31, 200.67, 46.09),
    (1882, 2026, 230.45, 187.15, 38.41),
    (1883, 2026, 153.63, 188.92, 23.05),
    (2485, 2026, 668.49, 200.33, 24.79),
    (2486, 2026, 614.79, 185.75, 24.79),
    (2487, 2026, 524.74, 175.81, 29.75),
    (2489, 2026, 542.40, 223.43, 14.87),
    (2496, 2026, 509.68, 167.90, 24.79);

-- Table 3: Income Data
INSERT INTO IncomeData (CityID, Year, Avg_Monthly_Net_Salary_USD) VALUES
    (608, 2026, 203.77),
    (609, 2026, 137.84),
    (610, 2026, 142.43),
    (612, 2026, 185.77),
    (712, 2026, 1638.20),
    (714, 2026, 1688.81),
    (718, 2026, 1403.33),
    (716, 2026, 1423.64),
    (715, 2026, 2304.05),
    (2741, 2026, 118.21),
    (2754, 2026, 164.12),
    (2742, 2026, 56.53),
    (2748, 2026, 55.30),
    (1881, 2026, 476.46),
    (1882, 2026, 316.87),
    (1883, 2026, 768.17),
    (2485, 2026, 699.88),
    (2486, 2026, 651.21),
    (2487, 2026, 461.51),
    (2489, 2026, 524.01),
    (2496, 2026, 506.35);

COMMIT;
