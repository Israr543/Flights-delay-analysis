/* ============================================================
   🚀 CLEAN DATA WAREHOUSE SETUP (ONE CLICK, NO ERRORS)
   ============================================================ */

-------------------------------------------------------------
-- 0. USE THE DATABASE (NO CREATE DATABASE)
-------------------------------------------------------------
USE AirDW;
GO


-------------------------------------------------------------
-- 1. CREATE SCHEMAS IF NOT EXISTS
-------------------------------------------------------------
IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = 'staging')
    EXEC('CREATE SCHEMA staging');
GO
-- dbo always exists — do NOT recreate.


-------------------------------------------------------------
-- 2. DROP ALL TABLES SAFELY (IF THEY EXIST)
-------------------------------------------------------------
DROP TABLE IF EXISTS dbo.FactFlights;
DROP TABLE IF EXISTS dbo.DimRoute;
DROP TABLE IF EXISTS dbo.DimAirport;
DROP TABLE IF EXISTS dbo.DimAircraft;
DROP TABLE IF EXISTS dbo.DimOperatingAirline;
DROP TABLE IF EXISTS dbo.DimAirline;
DROP TABLE IF EXISTS dbo.DimDate;
DROP TABLE IF EXISTS staging.FlightsRaw;
GO


/* ============================================================
   3. CREATE TABLES FRESH
   ============================================================ */

-------------------------------------------------------------
-- STAGING TABLE
-------------------------------------------------------------
CREATE TABLE staging.FlightsRaw (
    LoadID INT IDENTITY(1,1) PRIMARY KEY,
    SourceFileName VARCHAR(255),
    LoadDate DATETIME DEFAULT GETDATE(),

    FlightDate VARCHAR(50),
    Airline VARCHAR(200),
    Origin VARCHAR(50),
    Dest VARCHAR(50),
    Cancelled VARCHAR(10),
    Diverted VARCHAR(10),
    CRSDepTime VARCHAR(20),
    DepTime VARCHAR(20),
    DepDelayMinutes VARCHAR(50),
    DepDelay VARCHAR(50),
    ArrTime VARCHAR(20),
    ArrDelayMinutes VARCHAR(50),
    AirTime VARCHAR(50),
    CRSElapsedTime VARCHAR(50),
    ActualElapsedTime VARCHAR(50),
    Distance VARCHAR(50),
    Year VARCHAR(10),
    Quarter VARCHAR(10),
    Month VARCHAR(10),
    DayofMonth VARCHAR(10),
    DayOfWeek VARCHAR(10),
    Marketing_Airline_Network VARCHAR(200),
    Operated_or_Branded_Code_Share_Partners VARCHAR(200),
    DOT_ID_Marketing_Airline VARCHAR(50),
    IATA_Code_Marketing_Airline VARCHAR(20),
    Flight_Number_Marketing_Airline VARCHAR(50),
    Operating_Airline VARCHAR(200),
    DOT_ID_Operating_Airline VARCHAR(50),
    IATA_Code_Operating_Airline VARCHAR(20),
    Tail_Number VARCHAR(50),
    Flight_Number_Operating_Airline VARCHAR(50),
    OriginAirportID VARCHAR(50),
    OriginAirportSeqID VARCHAR(50),
    OriginCityMarketID VARCHAR(50),
    OriginCityName VARCHAR(200),
    OriginState VARCHAR(50),
    OriginStateFips VARCHAR(50),
    OriginStateName VARCHAR(100),
    OriginWac VARCHAR(50),
    DestAirportID VARCHAR(50),
    DestAirportSeqID VARCHAR(50),
    DestCityMarketID VARCHAR(50),
    DestCityName VARCHAR(200),
    DestState VARCHAR(50),
    DestStateFips VARCHAR(50),
    DestStateName VARCHAR(100),
    DestWac VARCHAR(50),
    DepDel15 VARCHAR(10),
    DepartureDelayGroups VARCHAR(50),
    DepTimeBlk VARCHAR(50),
    TaxiOut VARCHAR(50),
    WheelsOff VARCHAR(50),
    WheelsOn VARCHAR(50),
    TaxiIn VARCHAR(50),
    CRSArrTime VARCHAR(20),
    ArrDelay VARCHAR(50),
    ArrDel15 VARCHAR(10),
    ArrivalDelayGroups VARCHAR(50),
    ArrTimeBlk VARCHAR(50),
    DistanceGroup VARCHAR(50),
    DivAirportLandings VARCHAR(50)
);
GO


-------------------------------------------------------------
-- DIM DATE
-------------------------------------------------------------
CREATE TABLE dbo.DimDate (
    Date_Key INT PRIMARY KEY,
    FlightDate DATE,
    Year INT,
    Quarter INT,
    Month INT,
    MonthName VARCHAR(20),
    DayOfMonth INT,
    DayOfWeek INT,
    DayName VARCHAR(20),
    IsWeekend BIT
);
GO


-------------------------------------------------------------
-- DIM AIRLINE (MARKETING)
-------------------------------------------------------------
CREATE TABLE dbo.DimAirline (
    Airline_Key INT IDENTITY(1,1) PRIMARY KEY,
    DOT_ID_Marketing_Airline INT NULL,
    IATA_Code_Marketing_Airline VARCHAR(10),
    Airline_Name VARCHAR(200),
    Marketing_Airline_Network VARCHAR(100),
    Is_CodeShare BIT DEFAULT 0
);
GO


-------------------------------------------------------------
-- DIM OPERATING AIRLINE
-------------------------------------------------------------
CREATE TABLE dbo.DimOperatingAirline (
    OperatingAirline_Key INT IDENTITY(1,1) PRIMARY KEY,
    DOT_ID_Operating_Airline INT NULL,
    IATA_Code_Operating_Airline VARCHAR(10),
    Operating_Airline_Name VARCHAR(200)
);
GO


-------------------------------------------------------------
-- DIM AIRCRAFT
-------------------------------------------------------------
CREATE TABLE dbo.DimAircraft (
    Aircraft_Key INT IDENTITY(1,1) PRIMARY KEY,
    Tail_Number VARCHAR(50),
    Model VARCHAR(100),
    Capacity INT
);
GO


-------------------------------------------------------------
-- DIM AIRPORT
-------------------------------------------------------------
CREATE TABLE dbo.DimAirport (
    Airport_Key INT IDENTITY(1,1) PRIMARY KEY,
    AirportID INT,
    IATA_Code VARCHAR(10),
    AirportName VARCHAR(200),
    City VARCHAR(100),
    State VARCHAR(50),
    StateFips VARCHAR(10),
    CityMarketID INT,
    Latitude FLOAT,
    Longitude FLOAT
);
GO


-------------------------------------------------------------
-- DIM ROUTE
-------------------------------------------------------------
CREATE TABLE dbo.DimRoute (
    Route_Key INT IDENTITY(1,1) PRIMARY KEY,
    Origin_Airport_Key INT,
    Dest_Airport_Key INT,
    Distance FLOAT
);
GO


-------------------------------------------------------------
-- FACT TABLE
-------------------------------------------------------------
CREATE TABLE dbo.FactFlights (
    Flight_Key BIGINT IDENTITY(1,1) PRIMARY KEY,
    LoadID INT,

    Date_Key INT,
    Airline_Key INT,
    OperatingAirline_Key INT,
    Aircraft_Key INT,
    Origin_Airport_Key INT,
    Dest_Airport_Key INT,
    Route_Key INT,

    DepDelayMinutes FLOAT,
    ArrDelayMinutes FLOAT,
    Cancelled BIT,
    Diverted BIT,
    DepDel15 BIT,
    ArrDel15 BIT,
    AirTime FLOAT,
    TaxiOut FLOAT,
    TaxiIn FLOAT,
    Distance FLOAT,

    Raw_CRSDepTime VARCHAR(20),
    Raw_DepTime VARCHAR(20),
    Raw_CRSArrTime VARCHAR(20),
    Raw_ArrTime VARCHAR(20),
    Raw_FlightNumber_Marketing VARCHAR(50),
    Raw_TailNumber VARCHAR(50)
);
GO


/* ============================================================
   4. SAFE INDEX CREATION (NO DUPLICATES)
   ============================================================ */

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name='IX_Fact_Date')
    CREATE INDEX IX_Fact_Date ON dbo.FactFlights(Date_Key);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name='IX_Fact_Airline')
    CREATE INDEX IX_Fact_Airline ON dbo.FactFlights(Airline_Key);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name='IX_Fact_OriginDest')
    CREATE INDEX IX_Fact_OriginDest ON dbo.FactFlights(Origin_Airport_Key, Dest_Airport_Key);
GO


/* ============================================================
   🎉 DONE — Warehouse created successfully.
   ============================================================ */


   SELECT COUNT(Flight_Key) FROM Fact_Flights;