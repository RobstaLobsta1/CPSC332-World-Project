-- Use the base world database
USE world;

-- Add one city for each of the 6 states missing from the world database
-- Population: U.S. Census 2000 (same year as the existing US cities)
INSERT IGNORE INTO City (ID, Name, CountryCode, District, Population) VALUES
(4080, 'Wilmington', 'USA', 'Delaware',      72664),
(4081, 'Portland',   'USA', 'Maine',         64249),
(4082, 'Fargo',      'USA', 'North Dakota',  90599),
(4083, 'Burlington', 'USA', 'Vermont',       38889),
(4084, 'Charleston', 'USA', 'West Virginia', 53421),
(4085, 'Cheyenne',   'USA', 'Wyoming',       53011);

-- Drop existing tables
DROP TABLE IF EXISTS IncomeData;
DROP TABLE IF EXISTS CostOfLiving;
DROP TABLE IF EXISTS EconomicIndicators;

-- Table 1: Economic Indicators
CREATE TABLE EconomicIndicators (
	IndicatorID INT AUTO_INCREMENT PRIMARY KEY,
    CountryCode CHAR(3) NOT NULL,
	Year INT NOT NULL CHECK (Year <= 2026),
    GDP_Per_Capita_USD DECIMAL(10, 2),
    Unemployment_Rate_Pct DECIMAL(5,2),
    Inflation_Rate_Pct DECIMAL(8,2),
    FOREIGN KEY (CountryCode) REFERENCES Country(Code),
    UNIQUE(CountryCode, Year)
);

-- Table 2: Cost of Living
CREATE TABLE CostOfLiving (
	CostID INT AUTO_INCREMENT PRIMARY KEY,
    CityID INT NOT NULL,
    Year INT NOT NULL CHECK (Year <= 2026),
    Avg_Monthly_Rent_USD DECIMAL(10,2),
    -- Monthly grocery expenses using the Western food basket
    Avg_Grocery_Cost_USD DECIMAL(6,2),
    Monthly_Transit_Pass_USD DECIMAL(6,2),
    FOREIGN KEY (CityID) REFERENCES City(ID) ON DELETE CASCADE,
    UNIQUE(CityID, Year)
);

-- Table 3: Income Data
CREATE TABLE IncomeData (
    IncomeID INT AUTO_INCREMENT PRIMARY KEY,
    CityID INT NOT NULL,
    Year INT NOT NULL CHECK (Year <= 2026),

    Avg_Monthly_Net_Salary_USD DECIMAL(10,2),

    -- Median_Household_Income_USD DECIMAL(10,2),
    -- Poverty_Rate_Pct DECIMAL(5,2),

    FOREIGN KEY (CityID) REFERENCES City(ID)
        ON DELETE CASCADE,

    UNIQUE(CityID, Year)
);

ALTER TABLE City
ADD CONSTRAINT fk_city_country
FOREIGN KEY (CountryCode)
REFERENCES Country(Code);

ALTER TABLE CountryLanguage
ADD CONSTRAINT fk_language_country
FOREIGN KEY (CountryCode)
REFERENCES Country(Code);
