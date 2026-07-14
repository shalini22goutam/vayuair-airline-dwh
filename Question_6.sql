/*
Question 6:

The sales fact is the biggest table in the warehouse. Partition it by date using a partition function 
and a partition scheme. 
Then run two queries: one that filters on the partition key, and one that filters on a non-partition column. 
Acceptance criteria: a partition function and scheme exist and the fact sits on the scheme; you show, using 
the actual execution plan, that the first query prunes to a small number of partitions and the second does
not, and you explain why.
*/

USE VayuAir;

CREATE PARTITION FUNCTION pf_booking_date (INT)
AS RANGE RIGHT
FOR VALUES
(
    20241201,
    20250101,
    20250201,
    20250301,
    20250401,
    20250501,
    20250601,
    20250701,
    20250801,
    20250901,
    20251001,
    20251101,
    20251201,
    20260101,
    20260201,
    20260301
);

CREATE PARTITION SCHEME ps_booking_date
AS PARTITION pf_booking_date
ALL TO ([PRIMARY]);

CREATE TABLE dw.FactTicketSalesPartitioned
(
    passenger_key INT,
    flight_key INT,
    booking_date_key INT,
    travel_date_key INT,
    fare_amount DECIMAL(18,2),
    tax_amount DECIMAL(18,2),
    miles_earned INT
)
ON ps_booking_date(booking_date_key);

INSERT INTO dw.FactTicketSalesPartitioned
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
    passenger_key,
    flight_key,
    booking_date_key,
    travel_date_key,
    fare_amount,
    tax_amount,
    miles_earned
FROM dw.FactTicketSales;


-- The screenshot for execution plan for both FactTicketSalesPartitioned and FactTicketSales is available in Results folder.

/*
Explaination

The first query filters on booking_date_key, which is the partitioning column. SQL Server can identify the relevant partition(s) using the partition function 
and scans only those partitions (partition elimination).

The second query filters on travel_date_key, which is not the partitioning column. Although the table is partitioned, SQL Server cannot determine which 
partitions contain the matching rows based on travel_date_key, so it scans all partitions before applying the filter.
*/


SET SHOWPLAN_XML ON;
GO

SELECT *
FROM dw.FactTicketSalesPartitioned
WHERE booking_date_key BETWEEN 20250301 AND 20250331;

SELECT *
FROM dw.FactTicketSalesPartitioned
WHERE travel_date_key BETWEEN 20250301 AND 20250331;

SET SHOWPLAN_XML OFF;
GO

/*
Approach: Created a partition function and partition scheme based on booking_date_key, built a partitioned version of the
fact table, and loaded the existing data. Executed two queries—one filtering on the partition key and another on a 
non-partition column—and compared their execution plans to observe partition pruning behavior.

Result: Successfully partitioned the fact table on booking_date_key. The execution plan showed that the query filtering
on the partition key accessed only the relevant partitions (partition elimination), while the query filtering on 
travel_date_key scanned all partitions because it was not the partitioning column.
*/