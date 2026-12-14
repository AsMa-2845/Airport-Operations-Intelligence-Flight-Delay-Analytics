--Which flight routes experience the highest departure and arrival delays?
/* Origin Airport.
Destination Airport.
Total Flights.
Average Departure Delay.
Average Arrival Delay.
Delayed Flights.
Delay Rate. */ 
SELECT top 10
    f.ORIGIN AS Origin_Airport,
    f.DEST AS Destination_Airport,

    COUNT(*) AS Total_Flights,

    SUM(CASE
        WHEN f.DEP_DELAY > 0 THEN 1
        ELSE 0
    END) AS Delayed_Flights,

    CAST(
        SUM(CASE WHEN f.DEP_DELAY > 0 THEN 1.0 ELSE 0 END)
        * 100.0 / NULLIF(COUNT(f.DEP_DELAY), 0)
        AS DECIMAL(5,2)
    ) AS Delay_Rate,

    CAST(
        AVG(f.DEP_DELAY) AS DECIMAL(10,2)
    ) AS Avg_Departure_Delay,

    CAST(
        AVG(f.ARR_DELAY) AS DECIMAL(10,2)
    ) AS Avg_Arrival_Delay

FROM fact_flights f

GROUP BY
    f.ORIGIN,
    f.DEST

HAVING COUNT(*) >= 500

ORDER BY Delayed_Flights DESC;


-------------------------------------------------------------
--Departure Delay vs Arrival Delay
/* 1. Avg Departure Delay: „ Ê”ÿ «· √ŒÌ— ⁄‰œ «·≈ﬁ·«⁄.
2. Avg Arrival Delay: „ Ê”ÿ «· √ŒÌ— ⁄‰œ «·Ê’Ê·.
3. Delay Reduction: «·›—ﬁ »Ì‰ „ Ê”ÿ  √ŒÌ— «·≈ﬁ·«⁄ Ê„ Ê”ÿ  √ŒÌ— «·Ê’Ê·.
*/

SELECT
    a.AirlineName,

    COUNT(*) AS Total_Flights,

    CAST(AVG(f.DEP_DELAY) AS DECIMAL(10,2))
        AS Avg_Departure_Delay,

    CAST(AVG(f.ARR_DELAY) AS DECIMAL(10,2))
        AS Avg_Arrival_Delay,

    CAST(
        AVG(f.DEP_DELAY) - AVG(f.ARR_DELAY)
        AS DECIMAL(10,2)
    ) AS Delay_Reduction

FROM fact_flights f

JOIN dim_airline a
    ON f.AIRLINE_CODE = a.AirlineCode

WHERE
    f.DEP_DELAY IS NOT NULL
    AND f.ARR_DELAY IS NOT NULL

GROUP BY
    a.AirlineName

ORDER BY
    Delay_Reduction DESC;


    -----------------------------------------------------------
    --Delay Severity Analysis
    --· √ŒÌ—«  «··Ì » Õ’· ⁄‰œ‰« »”Ìÿ… Ê·« ‘œÌœ…ø
    /* Â‰ﬁ”„ «·—Õ·«  «·„ √Œ—… ≈·Ï ›∆« :
- 1ñ15 œﬁÌﬁ…: Minor Delay
- 16ñ30 œﬁÌﬁ…: Moderate Delay
- 31ñ60 œﬁÌﬁ…: Major Delay
- √ﬂÀ— „‰ 60 œﬁÌﬁ…: Severe Delay */


SELECT
    CASE
        WHEN DEP_DELAY BETWEEN 1 AND 15
            THEN '1-15 Minutes'
        WHEN DEP_DELAY BETWEEN 16 AND 30
            THEN '16-30 Minutes'
        WHEN DEP_DELAY BETWEEN 31 AND 60
            THEN '31-60 Minutes'
        WHEN DEP_DELAY > 60
            THEN 'Above 60 Minutes'
    END AS Delay_Category,

    COUNT(*) AS Delayed_Flights,

    CAST(
        COUNT(*) * 100.0 /
        SUM(COUNT(*)) OVER()
        AS DECIMAL(5,2)
    ) AS Percentage

FROM fact_flights

WHERE DEP_DELAY > 0

GROUP BY
    CASE
        WHEN DEP_DELAY BETWEEN 1 AND 15
            THEN '1-15 Minutes'
        WHEN DEP_DELAY BETWEEN 16 AND 30
            THEN '16-30 Minutes'
        WHEN DEP_DELAY BETWEEN 31 AND 60
            THEN '31-60 Minutes'
        WHEN DEP_DELAY > 60
            THEN 'Above 60 Minutes'
    END

ORDER BY
    MIN(DEP_DELAY); -- „·«ÕŸ…: «·‰”» „Õ”Ê»… „‰ ≈Ã„«·Ì «·—Õ·«  «· Ì ·œÌÂ« DEP_DELAY > 0° Ê·Ì”  „‰ ≈Ã„«·Ì «·—Õ·«  «·»«·€ „·ÌÊ‰Ì —Õ·….

    -------------------------------------------------------------

    --≈ÌÂ √”»«» ≈·€«¡ «·—Õ·« ø ÊÂ· ›Ì ‘—ﬂ… ÿÌ—«‰ √Ê ”»» „⁄Ì‰ „”ƒÊ· ⁄‰ ‰”»… ﬂ»Ì—… „‰ «·≈·€«¡« ø


    SELECT
    c.CancelReason,
    c.ReasonGroup,

    COUNT(*) AS Cancelled_Flights,

    CAST(
        COUNT(*) * 100.0 /
        SUM(COUNT(*)) OVER()
        AS DECIMAL(5,2)
    ) AS Cancellation_Percentage

FROM fact_flights f

JOIN dim_cancellation c
    ON f.CANCEL_REASON_ADJ = c.CancelReason

WHERE f.CANCELLED = 1

GROUP BY
    c.CancelReason,
    c.ReasonGroup

ORDER BY
    Cancelled_Flights DESC;
-------------------------------------------------------------------------
--Cancellation by Airline
--Â· «·≈·€«¡«  „Ê“⁄… »«· ”«ÊÌ »Ì‰ ‘—ﬂ«  «·ÿÌ—«‰° Ê·« ›Ì ‘—ﬂ«  ⁄‰œÂ« „‘ﬂ·… √ﬂ»— „‰ €Ì—Â«ø
SELECT
    a.AirlineName,

    COUNT(*) AS Total_Flights,

    SUM(CASE
        WHEN f.CANCELLED = 1 THEN 1
        ELSE 0
    END) AS Cancelled_Flights,

    CAST(
        SUM(CASE
            WHEN f.CANCELLED = 1 THEN 1.0
            ELSE 0
        END) * 100.0 / COUNT(*)
        AS DECIMAL(5,2)
    ) AS Cancellation_Rate

FROM fact_flights f

JOIN dim_airline a
    ON f.AIRLINE_CODE = a.AirlineCode

GROUP BY
    a.AirlineName

ORDER BY
    Cancellation_Rate DESC;
    -----------------------------------------------------------------
    --Time Analysis by Hour
--⁄«Ì“Ì‰ ‰⁄—›: ≈ÌÂ ”«⁄«  «·ÌÊ„ «··Ì »ÌÕ’· ›ÌÂ« √ﬂ»— „⁄œ·  √ŒÌ—ø

SELECT
    h.DepHour,
    h.HourLabel,
    h.DayPeriod,

    COUNT(*) AS Total_Flights,

    SUM(CASE
        WHEN f.DEP_DELAY > 0 THEN 1
        ELSE 0
    END) AS Delayed_Flights,

    CAST(
        SUM(CASE
            WHEN f.DEP_DELAY > 0 THEN 1.0
            ELSE 0
        END) * 100.0 /
        NULLIF(COUNT(f.DEP_DELAY), 0)
        AS DECIMAL(5,2)
    ) AS Delay_Rate,

    CAST(
        AVG(f.DEP_DELAY)
        AS DECIMAL(10,2)
    ) AS Avg_Departure_Delay

FROM fact_flights f

JOIN dim_hour h
    ON f.DEP_HOUR = h.DepHour

GROUP BY
    h.DepHour,
    h.HourLabel,
    h.DayPeriod

ORDER BY
    h.DepHour;
    ---------------------------------------------------------------------
    --Weekday Analysis
 SELECT
    DATENAME(WEEKDAY, FL_DATE) AS Day_Name,

    COUNT(*) AS Total_Flights,

    SUM(CASE
        WHEN DEP_DELAY > 0 THEN 1
        ELSE 0
    END) AS Delayed_Flights,

    CAST(
        SUM(CASE
            WHEN DEP_DELAY > 0 THEN 1.0
            ELSE 0
        END) * 100.0 /
        NULLIF(COUNT(DEP_DELAY), 0)
        AS DECIMAL(5,2)
    ) AS Delay_Rate,

    CAST(
        AVG(DEP_DELAY)
        AS DECIMAL(10,2)
    ) AS Avg_Departure_Delay

FROM fact_flights

GROUP BY
    DATENAME(WEEKDAY, FL_DATE),
    DATEPART(WEEKDAY, FL_DATE)

ORDER BY
    DATEPART(WEEKDAY, FL_DATE);
    ----------------------------------------------------------------------
  --Flight Distance Analysis
  --Â· ›Ì ‘ÂÊ— „⁄Ì‰… » ﬂÊ‰ ›ÌÂ« „⁄œ·«  «· √ŒÌ— √⁄·Ï „‰ €Ì—Â«ø
   SELECT
    CASE
        WHEN DISTANCE < 500 THEN 'Short'
        WHEN DISTANCE BETWEEN 500 AND 1500 THEN 'Medium'
        WHEN DISTANCE > 1500 THEN 'Long'
    END AS Distance_Category,

    COUNT(*) AS Total_Flights,

    SUM(CASE
        WHEN DEP_DELAY > 0 THEN 1
        ELSE 0
    END) AS Delayed_Flights,

    CAST(
        SUM(CASE
            WHEN DEP_DELAY > 0 THEN 1.0
            ELSE 0
        END) * 100.0 /
        NULLIF(COUNT(DEP_DELAY), 0)
        AS DECIMAL(5,2)
    ) AS Delay_Rate,

    CAST(
        AVG(DEP_DELAY)
        AS DECIMAL(10,2)
    ) AS Avg_Departure_Delay

FROM fact_flights

WHERE DISTANCE IS NOT NULL

GROUP BY
    CASE
        WHEN DISTANCE < 500 THEN 'Short'
        WHEN DISTANCE BETWEEN 500 AND 1500 THEN 'Medium'
        WHEN DISTANCE > 1500 THEN 'Long'
    END

ORDER BY
    CASE
        WHEN
            CASE
                WHEN DISTANCE < 500 THEN 'Short'
                WHEN DISTANCE BETWEEN 500 AND 1500 THEN 'Medium'
                WHEN DISTANCE > 1500 THEN 'Long'
            END = 'Short' THEN 1
        WHEN
            CASE
                WHEN DISTANCE < 500 THEN 'Short'
                WHEN DISTANCE BETWEEN 500 AND 1500 THEN 'Medium'
                WHEN DISTANCE > 1500 THEN 'Long'
            END = 'Medium' THEN 2
        ELSE 3
    END;

    --------------------------------------------------------------
    -- «ÌÂ «·‘—ﬂ«  «··Ì » ⁄„· —Õ·«  ÿÊÌ·Â 
    SELECT
    a.AirlineName,

    COUNT(*) AS Total_Flights,

    SUM(CASE
        WHEN f.DISTANCE > 1500 THEN 1
        ELSE 0
    END) AS Long_Flights,

    CAST(
        SUM(CASE
            WHEN f.DISTANCE > 1500 THEN 1.0
            ELSE 0
        END) * 100.0 / COUNT(*)
        AS DECIMAL(5,2)
    ) AS Long_Flight_Percentage,

    CAST(
        AVG(f.DISTANCE)
        AS DECIMAL(10,2)
    ) AS Avg_Distance

FROM fact_flights f

JOIN dim_airline a
    ON f.AIRLINE_CODE = a.AirlineCode

WHERE f.DISTANCE IS NOT NULL

GROUP BY
    a.AirlineName

ORDER BY
    Long_Flights DESC;



    ------------------------------------------------------------
    SELECT
    COLUMN_NAME,
    DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'fact_flights'
AND (
    COLUMN_NAME LIKE '%AIRCRAFT%'
    OR COLUMN_NAME LIKE '%PLANE%'
    OR COLUMN_NAME LIKE '%TAIL%'
    OR COLUMN_NAME LIKE '%MODEL%'
    OR COLUMN_NAME LIKE '%TYPE%'
);

SELECT
    COLUMN_NAME,
    DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'fact_flights'
AND COLUMN_NAME LIKE '%TAIL%';

--- «‘Â— «·„”«—«  «·ÿÊÌ·Â ·ﬂ· ‘—ﬂÂ for usa  
SELECT TOP 10
    f.ORIGIN,
    f.DEST,
    COUNT(*) AS Total_Flights,
    CAST(AVG(f.DISTANCE) AS DECIMAL(10,2)) AS Avg_Distance
FROM fact_flights f
JOIN dim_airline a
    ON f.AIRLINE_CODE = a.AirlineCode
WHERE
    a.AirlineName = 'United Air Lines Inc.'
    AND f.DISTANCE > 1500
GROUP BY
    f.ORIGIN,
    f.DEST
ORDER BY
    Total_Flights DESC;

    -----------------------------------------------------------------------------
    --⁄«Ì“Ì‰ ‰⁄—› √‘Â— «·„”«—«  «·ÿÊÌ·… ·ﬂ· ‘—ﬂ… ÿÌ—«‰.
    SELECT TOP 10
    f.ORIGIN,
    f.DEST,

    COUNT(*) AS Total_Flights,

    SUM(CASE
        WHEN f.DEP_DELAY > 0 THEN 1
        ELSE 0
    END) AS Delayed_Flights,

    CAST(
        SUM(CASE
            WHEN f.DEP_DELAY > 0 THEN 1.0
            ELSE 0
        END) * 100.0 /
        NULLIF(COUNT(f.DEP_DELAY), 0)
        AS DECIMAL(5,2)
    ) AS Delay_Rate,

    CAST(AVG(f.DEP_DELAY) AS DECIMAL(10,2))
        AS Avg_Departure_Delay,

    CAST(AVG(f.DISTANCE) AS DECIMAL(10,2))
        AS Avg_Distance

FROM fact_flights f

JOIN dim_airline a
    ON f.AIRLINE_CODE = a.AirlineCode

WHERE
    a.AirlineName = 'United Air Lines Inc.'
    AND f.DISTANCE > 1500

GROUP BY
    f.ORIGIN,
    f.DEST

HAVING COUNT(*) >= 500

ORDER BY
    Delay_Rate DESC;

    ---------------------------------------------------------------------
--    --Â· «·„‘ﬂ·… ›Ì „ÿ«— EWRø
--·«ÕŸ ≈‰ EWR ŸÂ— ›Ì ⁄œœ ﬂ»Ì— „‰ «·„”«—«  –«  «· √ŒÌ— «·„— ›⁄.

--⁄«Ì“Ì‰ ‰Œ »— Â· —Õ·«  United «·„€«œ—… „‰ EWR ⁄„Ê„« ⁄‰œÂ«  √ŒÌ— √⁄·Ï „‰ »«ﬁÌ «·„ÿ«—« .--

SELECT
    f.ORIGIN,

    COUNT(*) AS Total_Flights,

    SUM(CASE
        WHEN f.DEP_DELAY > 0 THEN 1
        ELSE 0
    END) AS Delayed_Flights,

    CAST(
        SUM(CASE
            WHEN f.DEP_DELAY > 0 THEN 1.0
            ELSE 0
        END) * 100.0 /
        NULLIF(COUNT(f.DEP_DELAY), 0)
        AS DECIMAL(5,2)
    ) AS Delay_Rate,

    CAST(
        AVG(f.DEP_DELAY)
        AS DECIMAL(10,2)
    ) AS Avg_Departure_Delay

FROM fact_flights f

JOIN dim_airline a
    ON f.AIRLINE_CODE = a.AirlineCode

WHERE a.AirlineName = 'United Air Lines Inc.'

GROUP BY f.ORIGIN

HAVING COUNT(*) >= 500

ORDER BY Delay_Rate DESC;



--«·ŒÿÊ… «· «·Ì…: Â· √”»«» «· √ŒÌ—  Œ ·› „‰ „ÿ«— ·· «‰Ìø
--Â‰ﬁ«—‰ √”»«» «· √ŒÌ— ›Ì EWR ÊDEN ÊIAH ÊORD° Ê‰‘Ê› Â· «·„‘ﬂ·… »”»» ‘—ﬂ… «·ÿÌ—«‰°
--«·ÿﬁ”° ‰Ÿ«„ «·„·«Õ… «·ÃÊÌ… NAS° √Ê Ê’Ê· «·ÿ«∆—… „ √Œ—… „‰ —Õ· Â« «·”«»ﬁ….

SELECT
    f.ORIGIN,
    COUNT(*) AS Total_Flights,

    SUM(CASE WHEN f.DELAY_DUE_CARRIER > 0
        THEN 1 ELSE 0 END) AS Carrier_Delays,

    SUM(CASE WHEN f.DELAY_DUE_WEATHER > 0
        THEN 1 ELSE 0 END) AS Weather_Delays,

    SUM(CASE WHEN f.DELAY_DUE_NAS > 0
        THEN 1 ELSE 0 END) AS NAS_Delays,

    SUM(CASE WHEN f.DELAY_DUE_LATE_AIRCRAFT > 0
        THEN 1 ELSE 0 END) AS Late_Aircraft_Delays,

    SUM(CASE WHEN f.DELAY_DUE_SECURITY > 0
        THEN 1 ELSE 0 END) AS Security_Delays

FROM fact_flights f
JOIN dim_airline a
    ON f.AIRLINE_CODE = a.AirlineCode

WHERE a.AirlineName = 'United Air Lines Inc.'
  AND f.ORIGIN IN ('EWR', 'DEN', 'IAH', 'ORD')

GROUP BY f.ORIGIN
ORDER BY f.ORIGIN;

-------------------------------------------------------------------------------------------
--Airline vs Airport Performance Analysis
--«·›ﬂ—… »»”«ÿ…: Â‰ﬁ«—‰ √œ«¡ ‘—ﬂ«  «·ÿÌ—«‰ «·„Œ ·›… œ«Œ· ‰›” «·„ÿ«—° Ê‰‘Ê› Â· United ⁄‰œÂ«  √ŒÌ— √⁄·Ï „‰ «·„‰«›”Ì‰° Ê·« «·„ÿ«— ‰›”Â »Ì‘Âœ  √ŒÌ—«  „⁄ „⁄Ÿ„ «·‘—ﬂ« .
--«·ŒÿÊ… «·√Ê·Ï: „ﬁ«—‰… ‘—ﬂ«  «·ÿÌ—«‰ œ«Œ· EWR ÊDEN

SELECT
    a.AirlineName,
    f.ORIGIN,

    COUNT(*) AS Total_Flights,

    SUM(CASE
        WHEN f.DEP_DELAY > 0 THEN 1
        ELSE 0
    END) AS Delayed_Flights,

    CAST(
        SUM(CASE
            WHEN f.DEP_DELAY > 0 THEN 1.0
            ELSE 0
        END) * 100.0 /
        NULLIF(COUNT(f.DEP_DELAY), 0)
        AS DECIMAL(5,2)
    ) AS Delay_Rate,

    CAST(
        AVG(f.DEP_DELAY)
        AS DECIMAL(10,2)
    ) AS Avg_Departure_Delay

FROM fact_flights f

JOIN dim_airline a
    ON f.AIRLINE_CODE = a.AirlineCode

WHERE f.ORIGIN IN ('EWR', 'DEN')

GROUP BY
    a.AirlineName,
    f.ORIGIN

HAVING COUNT(*) >= 500

ORDER BY
    f.ORIGIN,
    Delay_Rate DESC;


    -------------------------------------------------------------------
    --«·”ƒ«· «· Ã«—Ì «··Ì »‰Õ«Ê· ‰Ã«Ê» ⁄·ÌÂ:

--Â· United » Ê«ÃÂ  √ŒÌ—«  √⁄·Ï „‰ «·„‰«›”Ì‰ ›Ì ﬂ· ”«⁄«  «·ÌÊ„° Ê·« «·„‘ﬂ·… »  —ﬂ“ ›Ì ”«⁄«  „⁄Ì‰…ø
--Â· «·„‘ﬂ·… ›Ì √Êﬁ«  „⁄Ì‰… „‰ «·ÌÊ„ø
--⁄«Ì“Ì‰ ‰⁄—› Â· —Õ·«  United „‰ EWR »  √Œ— √ﬂÀ— ›Ì ”«⁄«  „⁄Ì‰… „ﬁ«—‰… »«·‘—ﬂ«  «·√Œ—Ï.

SELECT
    a.AirlineName,
    f.DEP_HOUR,

    COUNT(*) AS Total_Flights,

    SUM(CASE
        WHEN f.DEP_DELAY > 0 THEN 1
        ELSE 0
    END) AS Delayed_Flights,

    CAST(
        SUM(CASE
            WHEN f.DEP_DELAY > 0 THEN 1.0
            ELSE 0
        END) * 100.0 /
        NULLIF(COUNT(f.DEP_DELAY), 0)
        AS DECIMAL(5,2)
    ) AS Delay_Rate,

    CAST(
        AVG(f.DEP_DELAY)
        AS DECIMAL(10,2)
    ) AS Avg_Departure_Delay

FROM fact_flights f

JOIN dim_airline a
    ON f.AIRLINE_CODE = a.AirlineCode

WHERE f.ORIGIN = 'EWR'
  AND a.AirlineName IN (
      'United Air Lines Inc.',
      'JetBlue Airways',
      'Spirit Air Lines',
      'American Airlines Inc.',
      'Delta Air Lines Inc.'
  )

GROUP BY
    a.AirlineName,
    f.DEP_HOUR

HAVING COUNT(*) >= 100

ORDER BY
    f.DEP_HOUR,
    Delay_Rate DESC;
    ---------------------------------------------------------------------------
--    --«·ŒÿÊ… «· «·Ì…: «Œ »«— ›—÷Ì…  —«ﬂ„ «· √ŒÌ—« 
--⁄«Ì“Ì‰ ‰⁄—› Â· «·ÿ«∆—«  «· Ì  ’· „ √Œ—…  ƒÀ— ⁄·Ï —Õ·«  United «· «·Ì… „‰ EWRø

--Â‰Õ·· ”»» Late Aircraft Õ”» ”«⁄… «·„€«œ—….

SELECT
    f.DEP_HOUR,

    COUNT(*) AS Total_Flights,

    SUM(CASE
        WHEN f.DELAY_DUE_LATE_AIRCRAFT > 0
        THEN 1 ELSE 0
    END) AS Late_Aircraft_Delays,         --«·”ƒ«· «··Ì Â‰Œ »—Â: Â· ‰”»…  √ŒÌ—«  Late Aircraft » “Ìœ ›Ì «·„”«¡ »‰›” «·ÿ—Ìﬁ… «··Ì “«œ »Â« ≈Ã„«·Ì «· √ŒÌ—ø

    CAST(
        SUM(CASE
            WHEN f.DELAY_DUE_LATE_AIRCRAFT > 0
            THEN 1.0 ELSE 0
        END) * 100.0 /
        NULLIF(COUNT(*), 0)
        AS DECIMAL(5,2)
    ) AS Late_Aircraft_Rate,

    CAST(
        AVG(f.DELAY_DUE_LATE_AIRCRAFT)
        AS DECIMAL(10,2)
    ) AS Avg_Late_Aircraft_Delay

FROM fact_flights f

JOIN dim_airline a
    ON f.AIRLINE_CODE = a.AirlineCode

WHERE f.ORIGIN = 'EWR'
  AND a.AirlineName = 'United Air Lines Inc.'

GROUP BY f.DEP_HOUR

ORDER BY f.DEP_HOUR;

---------------------------------------------------------------------------
--«·ŒÿÊ… «· «·Ì…: ‰Õœœ Ê“‰ ﬂ· ”»» ›Ì «· √ŒÌ— «·„”«∆Ì
--»œ· „« ‰—ﬂ“ ⁄·Ï Late Aircraft ÊÕœÂ° ⁄«Ì“Ì‰ ‰ﬁ«—‰ «·√”»«» «·Œ„”… Õ”» › —«  «·ÌÊ„.
SELECT
    CASE
        WHEN f.DEP_HOUR < 12 THEN 'Morning'
        WHEN f.DEP_HOUR < 17 THEN 'Afternoon'
        ELSE 'Evening'
    END AS Day_Period,

    COUNT(*) AS Total_Flights,

    SUM(CASE WHEN f.DELAY_DUE_CARRIER > 0
        THEN 1 ELSE 0 END) AS Carrier_Delays,

    SUM(CASE WHEN f.DELAY_DUE_WEATHER > 0
        THEN 1 ELSE 0 END) AS Weather_Delays,

    SUM(CASE WHEN f.DELAY_DUE_NAS > 0
        THEN 1 ELSE 0 END) AS NAS_Delays,

    SUM(CASE WHEN f.DELAY_DUE_LATE_AIRCRAFT > 0
        THEN 1 ELSE 0 END) AS Late_Aircraft_Delays,

    SUM(CASE WHEN f.DELAY_DUE_SECURITY > 0
        THEN 1 ELSE 0 END) AS Security_Delays

FROM fact_flights f

JOIN dim_airline a
    ON f.AIRLINE_CODE = a.AirlineCode

WHERE f.ORIGIN = 'EWR'
  AND a.AirlineName = 'United Air Lines Inc.'

GROUP BY
    CASE
        WHEN f.DEP_HOUR < 12 THEN 'Morning'
        WHEN f.DEP_HOUR < 17 THEN 'Afternoon'
        ELSE 'Evening'
    END

ORDER BY
    CASE
        WHEN
            CASE
                WHEN f.DEP_HOUR < 12 THEN 'Morning'
                WHEN f.DEP_HOUR < 17 THEN 'Afternoon'
                ELSE 'Evening'
            END = 'Morning' THEN 1
        WHEN
            CASE
                WHEN f.DEP_HOUR < 12 THEN 'Morning'
                WHEN f.DEP_HOUR < 17 THEN 'Afternoon'
                ELSE 'Evening'
            END = 'Afternoon' THEN 2
        ELSE 3
    END;
    -----------------------------------------------------------
    --«·ŒÿÊ… «· «·Ì…: ‰Õœœ Â· «·„‘ﬂ·… „” „—… ÿÊ«· «·”‰…ø
--≈Õ‰« ⁄—›‰« ≈‰ «·„”«¡ √”Ê√ „‰ «·’»«Õ° ·ﬂ‰ Â· œÂ »ÌÕ’· ›Ì ﬂ· ‘ÂÊ— «·”‰…ø Ê·« ›ÌÂ ‘ÂÊ— „⁄Ì‰… » ﬂÊ‰ √”Ê√ø

--Â‰Õ·· United ›Ì EWR Õ”» «·‘Â—° Ê‰ﬁ«—‰:
--- Total Flights
--- Delayed Flights
--- Delay Rate
--- Avg Departure Delay
--- Late Aircraft Rate
SELECT
    MONTH(f.FL_DATE) AS Flight_Month,

    COUNT(*) AS Total_Flights,

    SUM(CASE
        WHEN f.DEP_DELAY > 0 THEN 1
        ELSE 0
    END) AS Delayed_Flights,

    CAST(
        SUM(CASE
            WHEN f.DEP_DELAY > 0 THEN 1.0
            ELSE 0
        END) * 100.0 /
        NULLIF(COUNT(f.DEP_DELAY), 0)
        AS DECIMAL(5,2)
    ) AS Delay_Rate,

    CAST(
        AVG(f.DEP_DELAY)
        AS DECIMAL(10,2)
    ) AS Avg_Departure_Delay,

    CAST(
        SUM(CASE
            WHEN f.DELAY_DUE_LATE_AIRCRAFT > 0
            THEN 1.0
            ELSE 0
        END) * 100.0 /
        NULLIF(COUNT(*), 0)
        AS DECIMAL(5,2)
    ) AS Late_Aircraft_Rate

FROM fact_flights f

JOIN dim_airline a
    ON f.AIRLINE_CODE = a.AirlineCode

WHERE f.ORIGIN = 'EWR'
  AND a.AirlineName = 'United Air Lines Inc.'

GROUP BY MONTH(f.FL_DATE)

ORDER BY Flight_Month;