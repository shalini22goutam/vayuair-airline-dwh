/*
Question 7:

Two written deliverables.
(a) Map every table in this pipeline to a medallion layer (bronze, silver, or gold) and say in a
line why each sits where. 
(b) Write a data contract for the bronze_bookings feed. 
Acceptance criteria: every table is assigned a layer with a short reason; the contract states the schema and types, 
the allowed values for fare_class and booking_status, a freshness or delivery SLA, the owner, and one example 
each of a breaking and a non-breaking change.

*/

/*

(a)

Data from source csv files is ingested into bronze layer first with minimal or no transformations.
bronze - bronze_aircraft, bronze_airports, bronze_flights, bronze_passengers, bronze_bookings, stg_passenger_updates

Cleaned and conformed data with passenger history maintained using SCD Type 2.
silver - dim_passengers_scd2

Loaded star schema optimized into gold for analytics.
gold - dim_date, dim_aircraft, dim_airport, dim_flight, dim_passenger_scd2, FactTicketSalesPartitioned


(b)

Contract:

schema and types:

                booking_id  INT
                passenger_id  INT
                flight_id   INT
                booking_date  DATE
                travel_date  DATE
                fare_class VARCHAR
                fare_amount DECIMAL 
                tax_amount DECIMAL 
                booking_status VARCHAR 
                miles_earned INT 

Allowed values 
                fare_class -   Economy / Premium Economy / Business / First
                booking_status -  Confirmed / Cancelled / NoShow


Freshness or delivery SLA - 24 hours

Owner - Vayu Air Data Engineering Team

Breaking change - If booking_id is changed from INT to VARCHAR, the join condition will fail while populating fact table - FactTicketSales
                    Removing booking_id
                    Renaming fare_amount

Non-breaking change - Adding an optional column such as discount_amount.

*/

