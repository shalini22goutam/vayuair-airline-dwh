/*
Question 5:

Rebuild the passenger dimension as Slowly Changing Dimension Type 2 (a new surrogate key per version, the stable 
business key, is_current, effective_from, effective_to). Apply stg_passenger_updates so that a changed tier or 
home airport expires the old version and opens a new one, and brand-new passengers are inserted.

Acceptance criteria: the two-step expire-then-insert pattern is used; a passenger who changed
shows two versions with correct is_current and effective dates; new passengers appear as a
single current row.
*/

USE VayuAir;

CREATE TABLE dw.dim_passenger_scd2(
    passenger_key INT IDENTITY(1,1) PRIMARY KEY, -- surrogate key
    passenger_id INT NOT NULL,  -- business key
    passenger_name NVARCHAR(255) ,
    home_airport_code CHAR(3) ,
    frequent_flyer_tier NVARCHAR(255),
    signup_date DATE,
    is_current BIT NOT NULL,
    effective_from DATE NOT NULL,
    effective_to DATE 
);

INSERT INTO dw.dim_passenger_scd2
(
    passenger_id,
    passenger_name,
    home_airport_code,
    frequent_flyer_tier,
    signup_date,
    is_current,
    effective_from,
    effective_to
)
SELECT
    passenger_id,
    passenger_name,
    home_airport_code,
    frequent_flyer_tier,
    signup_date,
    1,
    CAST(GETDATE() AS DATE),
    NULL
FROM dbo.bronze_passengers;

BEGIN TRANSACTION

MERGE dw.dim_passenger_scd2 AS tgt
USING dbo.stg_passenger_updates AS src
ON tgt.passenger_id = src.passenger_id AND tgt.is_current=1

WHEN MATCHED AND (tgt.home_airport_code <> src.home_airport_code
             OR  tgt.frequent_flyer_tier <> src.frequent_flyer_tier) THEN
    UPDATE SET
            tgt.is_current = 0,
            tgt.effective_to = CAST(GETDATE() AS DATE)

WHEN NOT MATCHED THEN
    INSERT (passenger_id, passenger_name, home_airport_code, frequent_flyer_tier, signup_date, is_current, effective_from, effective_to)
    VALUES (src.passenger_id, src.passenger_name, src.home_airport_code, src.frequent_flyer_tier, NULL, 1, CAST(GETDATE() AS DATE), NULL);

-- signup_date is unavailable in stg_passenger_updates.
-- Preserve it as NULL instead of assigning an incorrect value.

INSERT INTO dw.dim_passenger_scd2
(
    passenger_id,
    passenger_name,
    home_airport_code,
    frequent_flyer_tier,
    signup_date,
    is_current,
    effective_from,
    effective_to
)
SELECT
    src.passenger_id,
    src.passenger_name,
    src.home_airport_code,
    src.frequent_flyer_tier,
    tgt.signup_date,          
    1,
    CAST(GETDATE() AS DATE),
    NULL
FROM dbo.stg_passenger_updates src
JOIN dw.dim_passenger_scd2 tgt
    ON src.passenger_id = tgt.passenger_id
WHERE tgt.is_current = 0
AND tgt.effective_to = CAST(GETDATE() AS DATE);


COMMIT;

-- Verification queries

-- Updated record: history and current record
SELECT *
FROM dw.dim_passenger_scd2
WHERE passenger_id = 700000
ORDER BY effective_from;

-- new record: one current record
SELECT *
FROM dw.dim_passenger_scd2
WHERE passenger_id = 700001

/*
Approach: Created an SCD Type 2 passenger dimension with surrogate keys, business keys, versioning columns 
(is_current, effective_from, effective_to), and applied the expire-then-insert pattern. Existing records with changes 
in frequent flyer tier or home airport were expired using a MERGE statement, new versions were inserted with updated values,
and brand-new passengers were added as current records.

Result: Successfully maintained historical passenger records by preserving previous versions and creating new current 
versions for changed passengers. Verification confirmed that updated passengers had both historical and current records 
with correct effective dates, while new passengers were inserted as a single current record.
*/