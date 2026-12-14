--How is the overall flight operation performing?
/*
Total Flights
Cancelled Flights
Cancellation Rate %
Diverted Flights
Average Departure Delay */

SELECT
    COUNT(*) AS Total_Flights,

    SUM(CAST(CANCELLED AS INT)) AS Cancelled_Flights,

    CAST(
        SUM(CAST(CANCELLED AS INT)) * 100.0 / COUNT(*)
        AS DECIMAL(5,2)
    ) AS Cancellation_Rate,

    SUM(CAST(DIVERTED AS INT)) AS Diverted_Flights,

    CAST(AVG(DEP_DELAY) AS DECIMAL(10,2))
        AS Avg_Departure_Delay

FROM fact_flights;


------------------------------------------------------------------------------
--Which airlines have the highest cancellation and delay rates?
/* Query —ﬁ„ 2 ñ Airline Performance
Â‰ﬁ«—‰ ‘—ﬂ«  «·ÿÌ—«‰ „‰ ÕÌÀ:
- Total Flights
- Cancelled Flights
- Cancellation Rate %
- Average Departure Delay
- Average Arrival Delay   */


SELECT
    a.AirlineName,

    COUNT(*) AS Total_Flights,

    SUM(CAST(f.CANCELLED AS INT)) AS Cancelled_Flights,

    CAST(
        SUM(CAST(f.CANCELLED AS INT)) * 100.0 / COUNT(*)
        AS DECIMAL(5,2)
    ) AS Cancellation_Rate,

    CAST(AVG(f.DEP_DELAY) AS DECIMAL(10,2))
        AS Avg_Departure_Delay,

    CAST(AVG(f.ARR_DELAY) AS DECIMAL(10,2))
        AS Avg_Arrival_Delay

FROM fact_flights f

JOIN dim_airline a
    ON f.AIRLINE_CODE = a.AirlineCode

GROUP BY
    a.AirlineName

ORDER BY
    Cancellation_Rate DESC;

    ---------------------------------------------------------------
    --Which airports experience the highest flight delays?

/* Â‰»œ√ »«·„ÿ«—«  ﬂ„’œ— ··—Õ·« ° Ê‰Õ··:
- Total Departures
- Average Departure Delay
- Delayed Flights
- Delay Rate % 

- ·ÌÂ «” Œœ„‰« HAVING COUNT(*) >= 1000ø
⁄‘«‰ ‰” »⁄œ «·„ÿ«—«  «··Ì ⁄‰œÂ« ⁄œœ —Õ·«  ﬁ·Ì·°
Ê»«· «·Ì „„ﬂ‰  ŸÂ— ›Ì √⁄·Ï «·ﬁ«∆„… »”»» ⁄œœ „ÕœÊœ „‰ «·—Õ·« .
*/


SELECT
    a.AirportLabel,
    a.CityName,
    a.State,

    COUNT(*) AS Total_Departures,

    SUM(CASE
        WHEN f.DEP_DELAY > 0 THEN 1
        ELSE 0
    END) AS Delayed_Flights,

    CAST(
    SUM(CASE WHEN DEP_DELAY > 0 THEN 1.0 ELSE 0 END) --»ÌÕ”» «·—Õ·«  «··Ì ⁄‰œÂ« »Ì«‰«   √ŒÌ— ›⁄·Ì… ›ﬁÿ.
    AS DECIMAL(5,2)
) AS Delay_Rate ,

    CAST(AVG(f.DEP_DELAY) AS DECIMAL(10,2))
        AS Avg_Departure_Delay

FROM fact_flights f

JOIN dim_airport a
    ON f.ORIGIN = a.AirportCode

GROUP BY
    a.AirportLabel,
    a.CityName,
    a.State

HAVING COUNT(*) >= 1000

ORDER BY
    Delay_Rate DESC;
    ------------------------------------------------------------------------------------


    --What are the main causes of flight delays?
/*    Â· «· √ŒÌ— »”»»:
- Carrierø
- Weatherø
- NASø
- Securityø
- Late Aircraftø   */

SELECT
    'Carrier' AS Delay_Cause,
    SUM(DELAY_DUE_CARRIER) AS Total_Delay_Minutes,
    AVG(DELAY_DUE_CARRIER) AS Avg_Delay_Minutes
FROM fact_flights
WHERE DELAY_DUE_CARRIER > 0

UNION ALL

SELECT
    'Weather',
    SUM(DELAY_DUE_WEATHER),
    AVG(DELAY_DUE_WEATHER)
FROM fact_flights
WHERE DELAY_DUE_WEATHER > 0

UNION ALL

SELECT
    'NAS',
    SUM(DELAY_DUE_NAS),
    AVG(DELAY_DUE_NAS)
FROM fact_flights
WHERE DELAY_DUE_NAS > 0

UNION ALL

SELECT
    'Security',
    SUM(DELAY_DUE_SECURITY),
    AVG(DELAY_DUE_SECURITY)
FROM fact_flights
WHERE DELAY_DUE_SECURITY > 0

UNION ALL

SELECT
    'Late Aircraft',
    SUM(DELAY_DUE_LATE_AIRCRAFT),
    AVG(DELAY_DUE_LATE_AIRCRAFT)
FROM fact_flights
WHERE DELAY_DUE_LATE_AIRCRAFT > 0

ORDER BY Total_Delay_Minutes DESC; --«·«” ⁄·«„ «·Õ«·Ì ·„ ÌÕ”» ⁄œœ «·—Õ·«  «·„ √À—… »ﬂ· ”»».

--------------------------------------------------------------------------------------

--⁄œœ «·—Õ·«  «·„ √À—… »ﬂ· ”»»
--Which delay cause affects the highest number of flights?

SELECT
    'Late Aircraft' AS Delay_Cause,
    COUNT(CASE WHEN DELAY_DUE_LATE_AIRCRAFT > 0 THEN 1 END) AS Affected_Flights,
    SUM(DELAY_DUE_LATE_AIRCRAFT) AS Total_Delay_Minutes
FROM fact_flights

UNION ALL

SELECT
    'Carrier',
    COUNT(CASE WHEN DELAY_DUE_CARRIER > 0 THEN 1 END),
    SUM(DELAY_DUE_CARRIER)
FROM fact_flights

UNION ALL

SELECT
    'NAS',
    COUNT(CASE WHEN DELAY_DUE_NAS > 0 THEN 1 END),
    SUM(DELAY_DUE_NAS)
FROM fact_flights

UNION ALL

SELECT
    'Weather',
    COUNT(CASE WHEN DELAY_DUE_WEATHER > 0 THEN 1 END),
    SUM(DELAY_DUE_WEATHER)
FROM fact_flights

UNION ALL

SELECT
    'Security',
    COUNT(CASE WHEN DELAY_DUE_SECURITY > 0 THEN 1 END),
    SUM(DELAY_DUE_SECURITY)
FROM fact_flights

ORDER BY Total_Delay_Minutes DESC; -- — Ì» √”»«» «· √ŒÌ— Õ”» ⁄œœ «·—Õ·«  «·„ √À—…
-----------------------------------------------------------------------
--At which hours do flights experience the highest departure delays?
--»„⁄‰Ï: Â· «· √ŒÌ— »Ì“Ìœ ›Ì «·’»«Õ° «·ŸÂ—° Ê·« «·„”«¡ø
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
        END) * 100.0 / NULLIF(COUNT(f.DEP_DELAY), 0)
        AS DECIMAL(5,2)
    ) AS Delay_Rate,

    CAST(AVG(f.DEP_DELAY) AS DECIMAL(10,2))
        AS Avg_Departure_Delay

FROM fact_flights f

JOIN dim_hour h
    ON f.DEP_HOUR = h.DepHour

GROUP BY
    h.DepHour,
    h.HourLabel,
    h.DayPeriod

ORDER BY
    h.DepHour;
    ---------------------------------------------------------------------------------
--Which days of the week experience the highest flight delays?
--Ì⁄‰Ì Â· «· √ŒÌ— „— »ÿ »√Ì«„ „⁄Ì‰…ø ÊÂ· ÌÊ„ «·Ã„⁄… „À·« √”Ê√ „‰ «·À·«À«¡ø
SELECT
    DATENAME(WEEKDAY, FL_DATE) AS Day_Name,
    COUNT(*) AS Total_Flights,

    SUM(CASE
        WHEN DEP_DELAY > 0 THEN 1
        ELSE 0
    END) AS Delayed_Flights,

    CAST(
        SUM(CASE WHEN DEP_DELAY > 0 THEN 1.0 ELSE 0 END)
        * 100.0 / NULLIF(COUNT(DEP_DELAY), 0)
        AS DECIMAL(5,2)
    ) AS Delay_Rate,

    CAST(
        AVG(DEP_DELAY) AS DECIMAL(10,2)
    ) AS Avg_Departure_Delay

FROM fact_flights

GROUP BY DATENAME(WEEKDAY, FL_DATE)

ORDER BY
    CASE DATENAME(WEEKDAY, FL_DATE)
        WHEN 'Monday' THEN 1
        WHEN 'Tuesday' THEN 2
        WHEN 'Wednesday' THEN 3
        WHEN 'Thursday' THEN 4
        WHEN 'Friday' THEN 5
        WHEN 'Saturday' THEN 6
        WHEN 'Sunday' THEN 7
    END;


    ---------------------------------------------------------------------
   -- Which months have the highest flight delay and cancellation rates
   SELECT
    MONTH(FL_DATE) AS Month_Number,
    DATENAME(MONTH, FL_DATE) AS Month_Name,

    COUNT(*) AS Total_Flights,

    SUM(CASE
        WHEN DEP_DELAY > 0 THEN 1
        ELSE 0
    END) AS Delayed_Flights,

    CAST(
        SUM(CASE WHEN DEP_DELAY > 0 THEN 1.0 ELSE 0 END)
        * 100.0 / NULLIF(COUNT(DEP_DELAY), 0)
        AS DECIMAL(5,2)
    ) AS Delay_Rate,

    SUM(CASE
        WHEN CANCELLED = 1 THEN 1
        ELSE 0
    END) AS Cancelled_Flights,

    CAST(
        SUM(CASE WHEN CANCELLED = 1 THEN 1.0 ELSE 0 END)
        * 100.0 / COUNT(*)
        AS DECIMAL(5,2)
    ) AS Cancellation_Rate

FROM fact_flights

GROUP BY
    MONTH(FL_DATE),
    DATENAME(MONTH, FL_DATE)

ORDER BY Month_Number;

---------------------------------------------------------------------
--What are the main reasons behind flight cancellations?
SELECT
    d.CancelReason,
    d.ReasonGroup,

    COUNT(*) AS Cancelled_Flights,

    CAST(
        COUNT(*) * 100.0 /
        SUM(COUNT(*)) OVER()
        AS DECIMAL(5,2)
    ) AS Cancellation_Share

FROM fact_flights f

JOIN dim_cancellation d
    ON f.CANCEL_REASON_ADJ = d.CancelReason

WHERE f.CANCELLED = 1

GROUP BY
    d.CancelReason,
    d.ReasonGroup

ORDER BY Cancelled_Flights DESC;
------------------------------------------------------------------------------
--Which airlines have the highest cancellation rates, and what are their main cancellation reasons?
SELECT
    a.AirlineName,
    d.ReasonGroup,

    COUNT(*) AS Cancelled_Flights,

    CAST(
        COUNT(*) * 100.0 /
        SUM(COUNT(*)) OVER(PARTITION BY a.AirlineName)
        AS DECIMAL(5,2)
    ) AS Reason_Share_Within_Airline

FROM fact_flights f

JOIN dim_airline a
    ON f.AIRLINE_CODE = a.AirlineCode

JOIN dim_cancellation d
    ON f.CANCEL_REASON_ADJ = d.CancelReason

WHERE f.CANCELLED = 1

GROUP BY
    a.AirlineName,
    d.ReasonGroup

ORDER BY
    a.AirlineName,
    Cancelled_Flights DESC;



    ------------------------------------------------------------------------------------------
    --Airline Cancellation Rate vs Cancellation reason 
    /*- Total Flights
- Cancelled Flights
- Cancellation Rate
- √⁄·Ï ”»» ··≈·€«¡
*/


WITH AirlineStats AS
(
    SELECT
        a.AirlineName,
        COUNT(*) AS Total_Flights,
        SUM(CASE WHEN f.CANCELLED = 1 THEN 1 ELSE 0 END)
            AS Cancelled_Flights,

        CAST(
            SUM(CASE WHEN f.CANCELLED = 1 THEN 1.0 ELSE 0 END)
            * 100.0 / COUNT(*)
            AS DECIMAL(5,2)
        ) AS Cancellation_Rate

    FROM fact_flights f

    JOIN dim_airline a
        ON f.AIRLINE_CODE = a.AirlineCode

    GROUP BY a.AirlineName
),
ReasonStats AS
(
    SELECT
        a.AirlineName,
        d.ReasonGroup,
        COUNT(*) AS Reason_Count,

        ROW_NUMBER() OVER
        (
            PARTITION BY a.AirlineName
            ORDER BY COUNT(*) DESC
        ) AS rn

    FROM fact_flights f

    JOIN dim_airline a
        ON f.AIRLINE_CODE = a.AirlineCode

    JOIN dim_cancellation d
        ON f.CANCEL_REASON_ADJ = d.CancelReason

    WHERE f.CANCELLED = 1

    GROUP BY
        a.AirlineName,
        d.ReasonGroup
)

SELECT
    s.AirlineName,
    s.Total_Flights,
    s.Cancelled_Flights,
    s.Cancellation_Rate,
    r.ReasonGroup AS Main_Cancellation_Reason,
    r.Reason_Count

FROM AirlineStats s

JOIN ReasonStats r
    ON s.AirlineName = r.AirlineName
    AND r.rn = 1

ORDER BY s.Cancellation_Rate DESC;