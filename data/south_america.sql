-- South America
-- Data ranges from 2025-2026
-- Missing observations are SQL NULL. No table creation or deletion.
-- Run after the original World database and revised schema.sql.
-- Requires EconomicIndicators.CountryCode and the revised city-level tables.
-- Run once on a database without these regional records.
USE world;

START TRANSACTION;

-- 5 EconomicIndicators records
-- 5 countries: Colombia, Bolivia, Brazil, Chile, & Ecuador
INSERT INTO EconomicIndicators (`CountryCode`, `Year`, `GDP_Per_Capita_USD`, `Unemployment_Rate_Pct`, `Inflation_Rate_Pct`) VALUES
    ('COL', 2025, 8561.6, 8.4, 5.1),
    ('BOL', 2025, 5147.8, 2.5, 19.5),
    ('BRA', 2025, 10713, 5.8, 5),
    ('CHL', 2025, 17994.6, 8.9, 4.2),
    ('ECU', 2025, 7125.3, 3.2, 0.7);

-- 25 IncomeData records
-- 25 cities, 5 per country
-- Colombia: Barranquilla, Bucaramanga, Cali, Cartagena, Manizales
-- Bolivia: La Paz, El Alto, Cochabamba, Sucre, Tarija
-- Brazil: Sao Paulo, Rio de Janeiro, Brasilia, Fortaleza, Salvador
-- Chile: La Serena, Concepcion, Vina del Mar, Osorno, Valparaiso
-- Ecuador: Guayaquil, Quito, Cuenca, Ambato, Manta
INSERT INTO IncomeData (`CityID`, `Year`, `Avg_Monthly_Net_Salary_USD`) VALUES
    (2260, 2026, 485),
    (2263, 2026, 358.45),
    (2258, 2026, 494),
    (2261, 2026, 519.36),
    (2267, 2026, 394.77),
    (194, 2026, 694.67),
    (195, 2026, 355),
    (196, 2026, 554),
    (198, 2026, 329),
    (200, 2026, 326),
    (206, 2026, 899),
    (207, 2026, 551),
    (211, 2026, 824),
    (210, 2026, 510),
    (208, 2026, 401),
    (572, 2026, 774),
    (562, 2026, 581),
    (556, 2026, 803.64),
    (571, 2026, 673),
    (557, 2026, 678.36),
	(593, 2026, 590),
	(594, 2026, 607),
	(595, 2026, 546),
	(599, 2026, 675),
	(600, 2026, 535.61);

-- 25 CostOfLiving records (same 25 cities as above)
INSERT INTO CostOfLiving (`CityID`, `Year`, `Avg_Monthly_Rent_USD`, `Avg_Grocery_Cost_USD`, `Monthly_Transit_Pass_USD`) VALUES
    (2260, 2026, 601.77, 239.08, 63.7),
    (2263, 2026, 336.28, 258.54, 60.26),
    (2258, 2026, 507.52, 246.38, 60.26),
    (2261, 2026, 979.15, 288.96, 67.14),
    (2267, 2026, 334.85, 220.52, 51.65),
    (194, 2026, 210.45, 123.49, 15.08),
    (195, 2026, NULL, 123.49, NULL),
    (196, 2026, 128.99, 112.54, 15.08),
    (198, 2026, 369.43, 122.88, NULL),
    (200, 2026, 175.9, NULL, NULL),
    (206, 2026, 484.54, 208.35, 44.17),
    (207, 2026, 625.18, 198.01, 49.82),
    (211, 2026, 348.32, 187.98, 28.62),
    (210, 2026, 295.71, 194.97, 17.67),
    (208, 2026, 424.04, 195.88, 62.54),
    (572, 2026, 352.8, 231.78, 33.98),
    (562, 2026, 392.44, 226.6, 30.31),
    (556, 2026, 375.04, 216.87, 36.9),
    (571, 2026, 364.12, 215.35, 14.56),
    (557, 2026, 401.52, 227.52, 48.55),
	(593, 2026, 585.18, 191.32, 27),
	(594, 2026, 463.54, 196.49, 21),
	(595, 2026, 471.56, 200.14, 16),
	(599, 2026, 130, 124.71, 14),
	(600, 2026, 165, 164.25, 0);

COMMIT;
