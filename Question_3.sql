/*
Question 3:

Load the dimensions and the fact from the bronze_* tables, assigning the surrogate keys. 
Build a DimDate with a yyyymmdd integer DateKey. 
Populate the fact by joining bookings to the dimensions on their business keys. 
Acceptance criteria: dimensions and fact are populated; the fact row count matches bronze_bookings; 
every fact row resolves to all of its dimensions.
*/
USE VayuAir;

INSERT INTO dw.dim_date
(
    date_key,
    full_date,
    day_number,
    month_number,
    month_name,
    quarter_number,
    year_number,
    day_of_week_name
)
SELECT DISTINCT
       YEAR(dt) * 10000 +
       MONTH(dt) * 100 +
       DAY(dt) AS date_key,
       dt,
       DAY(dt),
       MONTH(dt),
       DATENAME(MONTH, dt),
       DATEPART(QUARTER, dt),
       YEAR(dt),
       DATENAME(WEEKDAY, dt)
FROM
(
      SELECT booking_date AS dt
      FROM dbo.bronze_bookings

      UNION

      SELECT travel_date
      FROM dbo.bronze_bookings

) d;

INSERT INTO dw.dim_passenger
(
    passenger_id,
    passenger_name,
    home_airport_code,
    frequent_flyer_tier,
    signup_date
)
SELECT
    passenger_id,
    passenger_name,
    home_airport_code,
    frequent_flyer_tier,
    signup_date
FROM dbo.bronze_passengers;


INSERT INTO dw.dim_airport
(
    airport_code,
    airport_name,
    city,
    country,
    region
)
SELECT
    airport_code,
    airport_name,
    city,
    country,
    region
FROM dbo.bronze_airports;

INSERT INTO dw.dim_aircraft
(
    aircraft_code,
    model,
    manufacturer,
    seat_capacity
)
SELECT
    aircraft_code,
    model,
    manufacturer,
    seat_capacity
FROM dbo.bronze_aircraft;

INSERT INTO dw.dim_flight
(
    flight_id,
    flight_number,
    origin_airport_key,
    dest_airport_key,
    aircraft_key,
    flight_date
)
SELECT
    f.flight_id,
    f.flight_number,
    oa.airport_key,
    da.airport_key,
    ac.aircraft_key,
    f.flight_date
FROM dbo.bronze_flights f
JOIN dw.dim_airport oa
    ON f.origin_airport_code = oa.airport_code
JOIN dw.dim_airport da
    ON f.dest_airport_code = da.airport_code
JOIN dw.dim_aircraft ac
    ON f.aircraft_code = ac.aircraft_code;

INSERT INTO dw.FactTicketSales
(
    passenger_key,
    flight_key,
    booking_date_key,
    travel_date_key,
    fare_amount,
    tax_amount,
    miles_earned
)
SELECT
    dp.passenger_key,
    df.flight_key,
    bd.date_key,
    td.date_key,
    b.fare_amount,
    b.tax_amount,
    b.miles_earned

FROM dbo.bronze_bookings b

INNER JOIN dw.dim_passenger dp
ON b.passenger_id = dp.passenger_id

INNER JOIN dw.dim_flight df
ON b.flight_id = df.flight_id

INNER JOIN dw.dim_date bd
ON b.booking_date = bd.full_date

INNER JOIN dw.dim_date td
ON b.travel_date = td.full_date;


-- Verification queries

SELECT
    (SELECT COUNT(*) FROM bronze_bookings) AS BronzeRows,
    (SELECT COUNT(*) FROM dw.FactTicketSales) AS FactRows;

SELECT *
FROM dw.FactTicketSales f
LEFT JOIN dw.dim_flight d
    ON f.flight_key = d.flight_key
WHERE d.flight_key IS NULL;

SELECT *
FROM dw.FactTicketSales f
LEFT JOIN dw.dim_passenger d
    ON f.passenger_key = d.passenger_key
WHERE d.passenger_key IS NULL;

SELECT *
FROM dw.FactTicketSales f
LEFT JOIN dw.dim_date d
    ON f.booking_date_key = d.date_key
WHERE d.date_key IS NULL;

SELECT *
FROM dw.FactTicketSales f
LEFT JOIN dw.dim_date d
    ON f.travel_date_key = d.date_key
WHERE d.date_key IS NULL;

/*
Approach: Loaded each dimension from the corresponding bronze table, generated a DimDate with a YYYYMMDD integer DateKey, 
and populated the FactTicketSales table by joining the bronze bookings with the dimensions using their business keys to 
retrieve the appropriate surrogate keys. Verified the load by comparing fact and source row counts and validating that 
every fact record successfully resolved to all required dimensions.

Result: Successfully populated all dimension and fact tables. The fact table row count matched the bronze_bookings table, 
and verification queries confirmed that every fact record was correctly linked to its corresponding dimensions with no
missing references.
*/