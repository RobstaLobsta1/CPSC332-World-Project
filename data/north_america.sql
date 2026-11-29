-- North America: imported from North_America(1).xlsx
-- Reporting year 2026 as labeled in workbook; source URLs and forecast status unverified.
-- Missing observations are SQL NULL. No table creation or deletion.
-- Run after the original World database and revised schema.sql.
-- Requires EconomicIndicators.CountryCode and the revised city-level tables.
-- Run once on a database without these regional records.
USE world;

START TRANSACTION;

-- 5 EconomicIndicators records
INSERT INTO EconomicIndicators (`CountryCode`, `Year`, `GDP_Per_Capita_USD`, `Unemployment_Rate_Pct`, `Inflation_Rate_Pct`) VALUES
    ('USA', 2026, 90026.5, 4.3, 2.9),
    ('CAN', 2026, 55697.7, 6.8, 2.1),
    ('MEX', 2026, 13889.2, 2.5, 3.8),
    ('CRI', 2026, 19970.1, 6.3, -0.1),
    ('GTM', 2026, 6598.2, 2.3, 1.5);

-- 20 IncomeData records
INSERT INTO IncomeData (`CityID`, `Year`, `Avg_Monthly_Net_Salary_USD`) VALUES
    (3813, 2026, 6283.49),
    (3794, 2026, 4100.75),
    (3793, 2026, 4805.81),
    (3795, 2026, 4761.47),
    (3796, 2026, 4222.76),
    (1822, 2026, 3522.1),
    (1812, 2026, 3560.91),
    (1818, 2026, 3601.06),
    (1810, 2026, 2939.77),
    (1811, 2026, 3174.3),
    (2515, 2026, 830.18),
    (2516, 2026, 900.91),
    (2523, 2026, 1060.65),
    (2518, 2026, 777.89),
    (2521, 2026, 1046.48),
    (584, 2026, 1034.4),
    (922, 2026, 656.41),
    (923, 2026, 620.39),
    (924, 2026, NULL),
    (925, 2026, NULL);

-- 20 CostOfLiving records
INSERT INTO CostOfLiving (`CityID`, `Year`, `Avg_Monthly_Rent_USD`, `Avg_Grocery_Cost_USD`, `Monthly_Transit_Pass_USD`) VALUES
    (3813, 2026, 2727.67, 531.12, 117.5),
    (3794, 2026, 2521.76, 487.19, 105),
    (3793, 2026, 4430.38, 598.54, 140),
    (3795, 2026, 2567.65, 443.89, 75),
    (3796, 2026, 1724.71, 372.34, 75),
    (1822, 2026, 1414.73, 386.38, 95.66),
    (1812, 2026, 1597.65, 358.22, 109.32),
    (1818, 2026, 1708.89, 410.05, 82.13),
    (1810, 2026, 1248.49, 349.67, 77.09),
    (1811, 2026, 1192.75, 403.28, 88.3),
    (2515, 2026, 1113.43, 296.94, 18.32),
    (2516, 2026, 969.23, 257.92, 29),
    (2523, 2026, 981.53, 286.37, 29.31),
    (2518, 2026, 777.89, 238.44, 24.42),
    (2521, 2026, 830.01, 249.07, 35.61),
    (584, 2026, 1243, 420.25, 67.48),
    (922, 2026, 824.99, 291.66, 11.02),
    (923, 2026, NULL, 291.66, NULL),
    (924, 2026, NULL, NULL, NULL),
    (925, 2026, 391.82, 270.19, NULL);

COMMIT;
