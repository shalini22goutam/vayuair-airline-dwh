/*
Question 1:

State the grain of the sales fact you will build, written as a comment, and classify every candidate column from 
bronze_bookings (joined to its flight) as a dimension key or a measure. 
Add one sentence naming which measures are additive and giving one example of a value that would not be additive. 
Acceptance criteria: a clear one-row grain statement; a correct split of columns into dimension keys versus measures:
one additive-versus-non-additive note.
*/

/*

-- Grain: One row represents one ticket sold (one passenger booking on one flight).

-- Dimensions
booking_id 
passenger_id 
flight_id 
booking_date 
travel_date 
fare_class
booking_status 
flight_number 
origin_airport_code 
dest_airport_code 
aircraft_code 
flight_date 

-- Measures
fare_amount 
tax_amount 
miles_earned 

-- Note
fare_amount, tax_amount &  miles_earned are additive measures because they can be summed across bookings, flights,
passengers, & dates.
A non-additive measure would be average fare per booking, cancellation percent since summing averages, percentages 
isn't meaningful.  

*/


