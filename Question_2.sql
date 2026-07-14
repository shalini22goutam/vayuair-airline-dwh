/*
Question 2:

Create a dw schema and write the star schema DDL: a central FactTicketSales at your declared grain plus the dimensions 
it needs (date, passenger, flight, airport, aircraft). 
Use surrogate keys on the dimensions and foreign keys on the fact, and keep only additive measures on the fact. 
Acceptance criteria: fact at the declared grain with surrogate-key foreign keys; each dimension has a surrogate 
primary key and keeps its business key.
*/

-- Solution 

USE VayuAir;

CREATE SCHEMA dw;


CREATE TABLE dw.dim_date
(
    date_key INT PRIMARY KEY,      -- Date key (YYYYMMDD)
    full_date DATE NOT NULL,
    day_number TINYINT,
    month_number TINYINT,
    month_name VARCHAR(20),
    quarter_number TINYINT,
    year_number SMALLINT,
    day_of_week_name VARCHAR(20)
);

CREATE TABLE dw.dim_passenger(
    passenger_key INT IDENTITY(1,1) PRIMARY KEY, -- surrogate key
    passenger_id INT NOT NULL UNIQUE,  -- business key
    passenger_name NVARCHAR(255) ,
    home_airport_code CHAR(3) ,
    frequent_flyer_tier NVARCHAR(255),
    signup_date DATE
);

CREATE TABLE dw.dim_airport(
    airport_key INT IDENTITY(1,1) PRIMARY KEY, -- surrogate key
    airport_code CHAR(3) NOT NULL UNIQUE,  -- business key
    airport_name NVARCHAR(255),
    city NVARCHAR(255),
    country NVARCHAR(255),
    region NVARCHAR(255)
);

CREATE TABLE dw.dim_aircraft(
    aircraft_key INT IDENTITY(1,1) PRIMARY KEY, -- surrogate key
    aircraft_code NVARCHAR(255) NOT NULL UNIQUE,  -- business key
    model NVARCHAR(255),
    manufacturer NVARCHAR(255),
    seat_capacity INT
);

CREATE TABLE dw.dim_flight(
    flight_key INT IDENTITY(1,1) PRIMARY KEY, -- surrogate key
    flight_id INT NOT NULL UNIQUE,  -- business key
    flight_number NVARCHAR(255),
    origin_airport_key INT,
    dest_airport_key INT,
    aircraft_key INT ,
    flight_date DATE 

    CONSTRAINT fk_flight_origin_airport_key
        FOREIGN KEY (origin_airport_key)
        REFERENCES dw.dim_airport(airport_key),

    CONSTRAINT fk_flight_dest_airport_key
        FOREIGN KEY (dest_airport_key)
        REFERENCES dw.dim_airport(airport_key),

    CONSTRAINT fk_flight_aircraft_key
        FOREIGN KEY (aircraft_key)
        REFERENCES dw.dim_aircraft(aircraft_key)
);

CREATE TABLE dw.FactTicketSales (
    booking_key INT IDENTITY(1,1) PRIMARY KEY, -- surrogate key
    passenger_key INT NOT NULL,
    flight_key INT NOT NULL,
    booking_date_key INT NOT NULL,
    travel_date_key INT NOT NULL,
    fare_amount DECIMAL(18,2),
    tax_amount DECIMAL(18,2),
    miles_earned BIGINT,

    CONSTRAINT fk_fact_passenger
        FOREIGN KEY (passenger_key)
        REFERENCES dw.dim_passenger(passenger_key),

    CONSTRAINT fk_fact_flight
        FOREIGN KEY (flight_key)
        REFERENCES dw.dim_flight(flight_key),

    CONSTRAINT fk_fact_booking_date
        FOREIGN KEY (booking_date_key)
        REFERENCES dw.dim_date(date_key),
    
    CONSTRAINT fk_fact_travel_date
        FOREIGN KEY (travel_date_key)
        REFERENCES dw.dim_date(date_key)
);


/*
Approach: Created the dw schema and defined dimension tables for Date, Passenger, Flight, Airport, and Aircraft, 
each with surrogate primary keys while preserving the original business keys. Built the FactTicketSales table at 
the declared grain with foreign key relationships to all dimensions and included only additive measures 
(fare_amount, tax_amount, and miles_earned).

Result: Implemented a normalized star schema that satisfies the required grain, enforces referential integrity through 
surrogate-key relationships, and provides a scalable foundation for analytical reporting.
*/