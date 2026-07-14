/*
Question 4:

Snowflake the geography. Normalise the airport dimension into three linked tables: airport, city, and country. 
Load them, and write one sentence on the trade-off you are making. 
Acceptance criteria: three linked tables with foreign keys; a query can resolve an airport all the way up to its country.
*/

-- airport > city > country

USE VayuAir;

CREATE TABLE dw.dim_country_sf(
    country_key INT IDENTITY(1,1) PRIMARY KEY, -- surrogate key
    country NVARCHAR(255)
);

CREATE TABLE dw.dim_city_sf(
    city_key INT IDENTITY(1,1) PRIMARY KEY, -- surrogate key
    city NVARCHAR(255),
    country_key INT

    CONSTRAINT UQ_City_Country
        UNIQUE(city, country_key),

    CONSTRAINT FK_City_Country
    FOREIGN KEY (country_key)
    REFERENCES dw.dim_country_sf(country_key)
);

CREATE TABLE dw.dim_airport_sf(
    airport_key INT IDENTITY(1,1) PRIMARY KEY, -- surrogate key
    airport_code CHAR(3) NOT NULL UNIQUE,  -- business key
    airport_name NVARCHAR(255),
    region NVARCHAR(255),
    city_key INT

    CONSTRAINT FK_Airport_City
    FOREIGN KEY (city_key)
    REFERENCES dw.dim_city_sf(city_key)
);


INSERT INTO dw.dim_country_sf
(
    country
)
SELECT
    DISTINCT country
FROM dbo.bronze_airports;

INSERT INTO dw.dim_city_sf
(
    city,
    country_key
)
SELECT
    DISTINCT
    a.city,
    dc.country_key
    
FROM dbo.bronze_airports a
JOIN dw.dim_country_sf dc ON  a.country=dc.country ;

INSERT INTO dw.dim_airport_sf
(
    airport_code,
    airport_name,
    region,
    city_key
)
SELECT
    a.airport_code,
    a.airport_name,
    a.region,
    dc.city_key
    
FROM dbo.bronze_airports a

JOIN dw.dim_country_sf dco
    ON a.country = dco.country

JOIN dw.dim_city_sf dc
    ON a.city = dc.city
   AND dco.country_key = dc.country_key 

/*
Trade off:

Snowflaking removes duplicated city and country data, improving consistency and reducing storage, 
but it requires additional joins which adds to complexity and performance.

*/

SELECT
    a.airport_name,
    c.city,
    co.country
FROM dw.dim_airport_sf a
JOIN dw.dim_city_sf c
    ON a.city_key = c.city_key
JOIN dw.dim_country_sf co
    ON c.country_key = co.country_key;

/*
Approach: Created dim_country_sf, dim_city_sf, and dim_airport_sf with surrogate keys and foreign key relationships. 
Loaded each table from the bronze airport data while preserving referential integrity, and validated the hierarchy by
 joining airport → city → country.

Result: Successfully implemented a snowflake geography model with linked dimension tables. The design reduces data 
redundancy and improves consistency, while introducing additional joins for analytical queries as the trade-off.
*/

