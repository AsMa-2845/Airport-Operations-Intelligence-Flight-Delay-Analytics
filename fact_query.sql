USE FlightsDB;
GO

SELECT
    name AS TableName,
    object_id
FROM sys.tables
ORDER BY name;

SELECT
    t.name AS TableName,
    SUM(p.rows) AS TotalRows
FROM sys.tables AS t
INNER JOIN sys.partitions AS p
    ON t.object_id = p.object_id
WHERE p.index_id IN (0, 1)
GROUP BY t.name
ORDER BY TotalRows DESC;



-----0-
SELECT
    COLUMN_NAME,
    DATA_TYPE,
    CHARACTER_MAXIMUM_LENGTH,
    NUMERIC_PRECISION,
    NUMERIC_SCALE,
    IS_NULLABLE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'fact_flights'
ORDER BY ORDINAL_POSITION;


------
SELECT
    MAX(LEN(ROUTE)) AS RouteLength,
    MAX(LEN(STATUS)) AS StatusLength,
    MAX(LEN(CANCELLATION_REASON)) AS CancellationReasonLength,
    MAX(LEN(CANCEL_REASON_ADJ)) AS CancelReasonAdjLength,
    MAX(LEN(DISTANCE_BAND)) AS DistanceBandLength
FROM fact_flights;


-------
SELECT
    SUM(CASE WHEN FL_DATE IS NULL THEN 1 ELSE 0 END) AS NullDate,
    SUM(CASE WHEN AIRLINE_CODE IS NULL THEN 1 ELSE 0 END) AS NullAirline,
    SUM(CASE WHEN FL_NUMBER IS NULL THEN 1 ELSE 0 END) AS NullFlightNumber,
    SUM(CASE WHEN ORIGIN IS NULL THEN 1 ELSE 0 END) AS NullOrigin,
    SUM(CASE WHEN DEST IS NULL THEN 1 ELSE 0 END) AS NullDestination
FROM fact_flights;



---
SELECT COUNT(*) AS DuplicateGroups
FROM
(
    SELECT
        FL_DATE,
        AIRLINE_CODE,
        FL_NUMBER,
        ORIGIN,
        DEST
    FROM fact_flights
    GROUP BY
        FL_DATE,
        AIRLINE_CODE,
        FL_NUMBER,
        ORIGIN,
        DEST
    HAVING COUNT(*) > 1
) AS Duplicates;

-----------------------
-- Airline
SELECT COUNT(*) AS MissingAirlines
FROM fact_flights f
LEFT JOIN dim_airline d
    ON f.AIRLINE_CODE = d.AirlineCode
WHERE d.AirlineCode IS NULL;


-- Origin Airports
SELECT COUNT(*) AS MissingOriginAirports
FROM fact_flights f
LEFT JOIN dim_airport d
    ON f.ORIGIN = d.AirportCode
WHERE d.AirportCode IS NULL;


-- Destination Airports
SELECT COUNT(*) AS MissingDestinationAirports
FROM fact_flights f
LEFT JOIN dim_airport d
    ON f.DEST = d.AirportCode
WHERE d.AirportCode IS NULL;


-- Departure Hour
SELECT COUNT(*) AS MissingDepartureHours
FROM fact_flights f
LEFT JOIN dim_hour d
    ON f.DEP_HOUR = d.DepHour
WHERE f.DEP_HOUR IS NOT NULL
AND d.DepHour IS NULL;


------------------------------------------
SELECT
    i.name AS PrimaryKeyName,
    c.name AS ColumnName
FROM sys.indexes i
JOIN sys.index_columns ic
    ON i.object_id = ic.object_id
    AND i.index_id = ic.index_id
JOIN sys.columns c
    ON ic.object_id = c.object_id
    AND ic.column_id = c.column_id
WHERE i.object_id = OBJECT_ID('dbo.fact_flights')
AND i.is_primary_key = 1;

--------------------------------
SELECT
    name AS IndexName,
    type_desc AS IndexType,
    is_primary_key,
    is_unique,
    is_disabled
FROM sys.indexes
WHERE object_id = OBJECT_ID('dbo.fact_flights');


-------------------------------------------------------------

ALTER TABLE fact_flights
ADD FlightID BIGINT IDENTITY(1,1) NOT NULL;


ALTER TABLE fact_flights
ADD CONSTRAINT PK_fact_flights
PRIMARY KEY CLUSTERED (FlightID);
-------------------------------------------------------------------
SELECT
    COUNT(*) AS TotalRows,
    COUNT(FlightID) AS NonNullIDs,
    COUNT(DISTINCT FlightID) AS UniqueIDs,
    MIN(FlightID) AS FirstID,
    MAX(FlightID) AS LastID
FROM fact_flights;

-------------------------------------------------------------------------------
SELECT
    TABLE_NAME,
    COLUMN_NAME,
    DATA_TYPE,
    CHARACTER_MAXIMUM_LENGTH,
    IS_NULLABLE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE
    (TABLE_NAME = 'fact_flights'
     AND COLUMN_NAME IN (
        'AIRLINE_CODE',
        'ORIGIN',
        'DEST',
        'DEP_HOUR',
        'CANCEL_REASON_ADJ'
     ))
OR
    (TABLE_NAME IN (
        'dim_airline',
        'dim_airport',
        'dim_hour',
        'dim_cancellation'
     ))
ORDER BY TABLE_NAME, COLUMN_NAME;


ALTER TABLE fact_flights
ALTER COLUMN CANCEL_REASON_ADJ VARCHAR(15) NULL;


SELECT
    COLUMN_NAME,
    DATA_TYPE,
    CHARACTER_MAXIMUM_LENGTH,
    IS_NULLABLE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'fact_flights'
AND COLUMN_NAME = 'CANCEL_REASON_ADJ';
-------------------------------------------------------
-----------------------------------------
-------------------------------------------------------
-------------------------------------------------------
-------------------------------------------------------
-------------------------------------------------------
-------------------------------------------------------
-------------------------------------------------------
-------------------------------------------------------
-------------------------------------------------------
-------------------------------------------------------
-------------------------------------------------------
-------------------------------------------------------
-------------------------------------------------------
-------------------------------------------------------



ALTER TABLE fact_flights
ALTER COLUMN CANCEL_REASON_ADJ VARCHAR(15) NULL;


-- 1. Airline Relationship
ALTER TABLE fact_flights
ADD CONSTRAINT FK_fact_flights_dim_airline
FOREIGN KEY (AIRLINE_CODE)
REFERENCES dim_airline (AirlineCode);


-- 2. Origin Airport Relationship
ALTER TABLE fact_flights
ADD CONSTRAINT FK_fact_flights_origin
FOREIGN KEY (ORIGIN)
REFERENCES dim_airport (AirportCode);


-- 3. Destination Airport Relationship
ALTER TABLE fact_flights
ADD CONSTRAINT FK_fact_flights_destination
FOREIGN KEY (DEST)
REFERENCES dim_airport (AirportCode);


-- 4. Departure Hour Relationship
ALTER TABLE fact_flights
ADD CONSTRAINT FK_fact_flights_dim_hour
FOREIGN KEY (DEP_HOUR)
REFERENCES dim_hour (DepHour);


-- 5. Cancellation Relationship
ALTER TABLE fact_flights
ADD CONSTRAINT FK_fact_flights_dim_cancellation
FOREIGN KEY (CANCEL_REASON_ADJ)
REFERENCES dim_cancellation (CancelReason);





SELECT
    fk.name AS ForeignKeyName,
    OBJECT_NAME(fk.parent_object_id) AS FactTable,
    COL_NAME(
        fkc.parent_object_id,
        fkc.parent_column_id
    ) AS FactColumn,
    OBJECT_NAME(fk.referenced_object_id) AS DimensionTable,
    COL_NAME(
        fkc.referenced_object_id,
        fkc.referenced_column_id
    ) AS DimensionColumn
FROM sys.foreign_keys fk
JOIN sys.foreign_key_columns fkc
    ON fk.object_id = fkc.constraint_object_id
WHERE fk.parent_object_id = OBJECT_ID('dbo.fact_flights');


ALTER TABLE fact_flights
DROP CONSTRAINT FK_fact_flights_dim_airline;

ALTER TABLE fact_flights
DROP CONSTRAINT FK_fact_flights_origin;

ALTER TABLE fact_flights
DROP CONSTRAINT FK_fact_flights_destination;

ALTER TABLE fact_flights
DROP CONSTRAINT FK_fact_flights_dim_hour;


---------------------------------------------------------
---------------------------------------------------------        Ì«—» «” — «” — 

SELECT
    t.name AS TableName,
    i.name AS PrimaryKeyName
FROM sys.tables t
JOIN sys.indexes i
    ON t.object_id = i.object_id
WHERE i.is_primary_key = 1
ORDER BY t.name;


SELECT COUNT(*) AS TotalForeignKeys
FROM sys.foreign_keys
WHERE parent_object_id = OBJECT_ID('dbo.fact_flights');




SELECT COUNT(*) AS TotalForeignKeys
FROM sys.foreign_keys
WHERE parent_object_id = OBJECT_ID('dbo.fact_flights');