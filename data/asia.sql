-- Asia Countries: 2025 national China data; other national and all city rows 2026.
-- Run once after world base and schema.sql. Missing observations are SQL NULL.
-- City IDs checked against database/world-mysql-creation-file-1.sql.
-- Reconstruction assumptions (confirm against original city source):
-- Chinese and Korean records follow the intended city order in the project sample.
-- India: pair salary and expense rows by original row order (Delhi, Mumbai,
-- Kolkata, Bangalore, Chennai); Chennai's incomplete row is interpreted as
-- rent 325, grocery NULL, transit 10.8. Excluded from complete budgets.
-- Osaka grocery .288 interpreted as 288 (reported decimal typo).
-- These mappings reproduce the report's aggregate checks; original city-level
-- source values have not been independently verified.
USE world;

START TRANSACTION;

-- Economic indicators: 5 countries.
INSERT INTO EconomicIndicators (`CountryCode`, `Year`, `GDP_Per_Capita_USD`, `Unemployment_Rate_Pct`, `Inflation_Rate_Pct`) VALUES
    ('CHN', 2025, 13862, 5.2, 0.7),
    ('KOR', 2026, 43512, 2.5, 2.7),
    ('JPN', 2026, 35400, 2.4, 2.3),
    ('SGP', 2026, 109120, 2, 1.9),
    ('IND', 2026, 2750, 4.9, 6.09);

-- City order: Chongqing, Shanghai, Beijing, Chengdu, Guangzhou, Seoul, Busan, Incheon, Daegu, Daejeon, Tokyo, Yokohama, Osaka, Nagoya, Sapporo, Singapore, Delhi, Mumbai, Kolkata, Bangalore, Chennai.
INSERT INTO IncomeData (`CityID`, `Year`, `Avg_Monthly_Net_Salary_USD`) VALUES
    (1892, 2026, 1381),
    (1890, 2026, 1071),
    (1891, 2026, 1622.84),
    (1898, 2026, 1383),
    (1897, 2026, 1547.7),
    (2331, 2026, 2750),
    (2332, 2026, 2630),
    (2333, 2026, 2562.2),
    (2334, 2026, 2192),
    (2335, 2026, 2909),
    (1532, 2026, 2507),
    (1533, 2026, 2308),
    (1534, 2026, 2191.33),
    (1535, 2026, 2270),
    (1536, 2026, 5097),
    (3208, 2026, 4330),
    (1025, 2026, 565),
    (1024, 2026, 455),
    (1026, 2026, 725),
    (1030, 2026, 933),
    (1027, 2026, 710);

INSERT INTO CostOfLiving (`CityID`, `Year`, `Avg_Monthly_Rent_USD`, `Avg_Grocery_Cost_USD`, `Monthly_Transit_Pass_USD`) VALUES
    (1892, 2026, 436, 195, 22),
    (1890, 2026, 1275, 231, 41),
    (1891, 2026, 1100, 215, 35),
    (1898, 2026, 475, 195, 26),
    (1897, 2026, 670, 230, 22),
    (2331, 2026, 975, 406, 51),
    (2332, 2026, 750, 489, 41),
    (2333, 2026, 585, 375, 48),
    (2334, 2026, 600, 447, 76),
    (2335, 2026, 400, 152, 11.5),
    (1532, 2026, 1290, 371, 95),
    (1533, 2026, 1100, 328, 50),
    (1534, 2026, 660, 288, 32.6),
    (1535, 2026, 330, 125, 88),
    (1536, 2026, 456, 270, 47),
    (3208, 2026, 2585, 350, 94.15),
    (1025, 2026, 275, 111, 11),
    (1024, 2026, 180, 112, 5.4),
    (1026, 2026, 656, 124, 18),
    (1030, 2026, 340, 129, 13),
    (1027, 2026, 325, NULL, 10.8);

COMMIT;
