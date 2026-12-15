-- ============================================================
-- PROJECT: Online Retail II – Data Analysis
-- SCRIPT : 02_clean.sql
-- PURPOSE: Clean, transform, and prepare raw data for analysis
-- DATABASE: PostgreSQL
-- ============================================================


-- STEP 1: CREATE STAGING TABLE
-- ------------------------------------------------------------
-- Convert raw TEXT columns into appropriate data types.
--
-- Transformations performed:
-- 1. Convert quantity into INTEGER.
-- 2. Convert invoice_date into TIMESTAMP using the
--    DD-MM-YYYY HH24:MI date format.
-- 3. Convert price into NUMERIC.
-- 4. Handle missing customer IDs by converting empty
--    strings into NULL values.
-- 5. Convert customer_id into BIGINT.
--
-- The staging table provides a structured version of
-- the original raw data for further cleaning.

DROP TABLE IF EXISTS stg_transactions;

CREATE TABLE stg_transactions AS
SELECT
    invoice,
    stock_code,
    description,
    quantity::INT AS quantity,
    TO_TIMESTAMP(invoice_date, 'DD-MM-YYYY HH24:MI')
        AS invoice_date,
    price::NUMERIC AS price,
    NULLIF(TRIM(customer_id), '')::NUMERIC::BIGINT
        AS customer_id,
    country
FROM raw_transactions;


-- STEP 2: CREATE CLEAN TRANSACTIONS TABLE
-- ------------------------------------------------------------
-- Apply data quality filters to retain valid sales records.
--
-- Cleaning operations:
--
-- 1. Remove records with missing customer IDs.
--    Customer-level analysis and RFM segmentation require
--    a valid customer identifier.
--
-- 2. Exclude cancelled invoices.
--    Invoices starting with 'C' represent cancellations.
--
-- 3. Remove non-positive quantities.
--    Excludes returns and invalid quantity records.
--
-- 4. Remove non-positive prices.
--    Excludes free items and invalid price records.
--
-- 5. Retain valid product stock codes.
--    Keep stock codes beginning with five digits.
--    This excludes service-related codes such as POST,
--    DOT, M, and ADJUST.
--
-- 6. Remove exact duplicate records using DISTINCT.
--    This is particularly important because the source
--    CSV files contain overlapping transaction records.


DROP TABLE IF EXISTS clean_transactions;

CREATE TABLE clean_transactions AS
SELECT DISTINCT
    invoice,
    stock_code,
    description,
    quantity,
    invoice_date,
    price,
    customer_id,
    country,

    -- Calculate revenue for each transaction line.
    ROUND(quantity * price, 2) AS revenue

FROM stg_transactions

WHERE customer_id IS NOT NULL
  AND invoice NOT LIKE 'C%'
  AND quantity > 0
  AND price > 0
  AND stock_code ~ '^[0-9]{5}';


-- STEP 3: VALIDATE CLEANED DATA
-- ------------------------------------------------------------
-- Check the total number of records remaining after cleaning.

SELECT COUNT(*) AS total_clean_records
FROM clean_transactions;


-- STEP 4: VERIFY DATA QUALITY
-- ------------------------------------------------------------
-- Check for missing values in important columns.

SELECT
    COUNT(*) FILTER (WHERE customer_id IS NULL)
        AS missing_customer_ids,

    COUNT(*) FILTER (WHERE invoice_date IS NULL)
        AS missing_invoice_dates,

    COUNT(*) FILTER (WHERE price IS NULL)
        AS missing_prices

FROM clean_transactions;


-- STEP 5: PREVIEW CLEANED DATA
-- ------------------------------------------------------------
-- Display the first 10 records to verify the final table.

SELECT *
FROM clean_transactions
LIMIT 10;


-- ============================================================
-- END OF SCRIPT
-- Next Step: Exploratory Data Analysis and Business Analysis
-- ============================================================
```