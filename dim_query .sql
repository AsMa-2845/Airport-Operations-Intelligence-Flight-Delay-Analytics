SELECT
    t.name AS TableName,
    c.name AS ColumnName,
    ty.name AS DataType,
    c.max_length,
    c.is_nullable,
    i.name AS PrimaryKey
FROM sys.tables t
JOIN sys.columns c
    ON t.object_id = c.object_id
JOIN sys.types ty
    ON c.user_type_id = ty.user_type_id
LEFT JOIN sys.index_columns ic
    ON c.object_id = ic.object_id
    AND c.column_id = ic.column_id
LEFT JOIN sys.indexes i
    ON ic.object_id = i.object_id
    AND ic.index_id = i.index_id
    AND i.is_primary_key = 1
WHERE t.name LIKE 'dim%'
ORDER BY t.name, c.column_id;


---- coulmn check 
SELECT
    'dim_airline' AS TableName,
    'AirlineName' AS ColumnName,
    MAX(LEN(AirlineName)) AS MaxLength
FROM dim_airline

UNION ALL

SELECT
    'dim_airport',
    'AirportLabel',
    MAX(LEN(AirportLabel))
FROM dim_airport

UNION ALL

SELECT
    'dim_airport',
    'CityName',
    MAX(LEN(CityName))
FROM dim_airport

UNION ALL

SELECT
    'dim_airport',
    'State',
    MAX(LEN(State))
FROM dim_airport

UNION ALL

SELECT
    'dim_airport',
    'CityState',
    MAX(LEN(CityState))
FROM dim_airport

UNION ALL

SELECT
    'dim_cancellation',
    'ReasonGroup',
    MAX(LEN(ReasonGroup))
FROM dim_cancellation

UNION ALL

SELECT
    'dim_hour',
    'HourLabel',
    MAX(LEN(HourLabel))
FROM dim_hour

UNION ALL

SELECT
    'dim_hour',
    'DayPeriod',
    MAX(LEN(DayPeriod))
FROM dim_hour;



-----
-- dim_airline
ALTER TABLE dim_airline
ALTER COLUMN AirlineName VARCHAR(50) NULL;


-- dim_airport
ALTER TABLE dim_airport
ALTER COLUMN AirportLabel VARCHAR(60) NULL;

ALTER TABLE dim_airport
ALTER COLUMN CityName VARCHAR(40) NULL;

ALTER TABLE dim_airport
ALTER COLUMN State VARCHAR(5) NULL;

ALTER TABLE dim_airport
ALTER COLUMN CityState VARCHAR(50) NULL;


-- dim_cancellation
ALTER TABLE dim_cancellation
ALTER COLUMN ReasonGroup VARCHAR(30) NULL;


-- dim_hour
ALTER TABLE dim_hour
ALTER COLUMN HourLabel VARCHAR(10) NULL;

ALTER TABLE dim_hour
ALTER COLUMN DayPeriod VARCHAR(15) NULL;

----------
SELECT
    TABLE_NAME,
    COLUMN_NAME,
    DATA_TYPE,
    CHARACTER_MAXIMUM_LENGTH,
    IS_NULLABLE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME LIKE 'dim%'
ORDER BY TABLE_NAME, ORDINAL_POSITION;



------
ALTER TABLE dim_airline
ALTER COLUMN AirlineName VARCHAR(50) NULL;


SELECT
    COLUMN_NAME,
    DATA_TYPE,
    CHARACTER_MAXIMUM_LENGTH
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'dim_airline';

-------------------------------------
SELECT
    COUNT(*) AS TotalRows,
    COUNT(CANCELLATION_REASON) AS OriginalReasonCount,
    COUNT(CANCEL_REASON_ADJ) AS AdjustedReasonCount
FROM fact_flights;

SELECT DISTINCT
    CANCEL_REASON_ADJ
FROM fact_flights
ORDER BY CANCEL_REASON_ADJ;




SELECT DISTINCT
    f.CANCEL_REASON_ADJ
FROM fact_flights f

EXCEPT

SELECT
    d.CancelReason
FROM dim_cancellation d;



SELECT
    d.CancelReason
FROM dim_cancellation d

EXCEPT

SELECT DISTINCT
    f.CANCEL_REASON_ADJ
FROM fact_flights f;