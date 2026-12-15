-- ============================================================
-- PROJECT: Online Retail II – Data Analysis
-- SCRIPT : 01_load_raw.sql
-- PURPOSE: Import raw transaction data into PostgreSQL
-- ============================================================

-- STEP 1: CREATE RAW TABLE
-- ------------------------------------------------------------
-- Create a staging table to store the original CSV data.
-- All columns are defined as TEXT to preserve the raw values
-- and prevent import failures caused by inconsistent data types.
--
-- Data cleaning and type conversions will be performed
-- in the subsequent SQL script.

DROP TABLE IF EXISTS raw_transactions;

CREATE TABLE raw_transactions (
    invoice       TEXT,
    stock_code    TEXT,
    description   TEXT,
    quantity      TEXT,
    invoice_date  TEXT,
    price         TEXT,
    customer_id   TEXT,
    country       TEXT
);


-- STEP 2: IMPORT RAW DATA
-- ------------------------------------------------------------
-- Import both CSV files into the raw_transactions table.
--
-- ENCODING: LATIN1
-- The source files use LATIN1 encoding, which supports special
-- characters such as the £ symbol.
--
-- HEADER: TRUE
-- Skips the column headers during import.

-- Replace these paths with the location of the CSV files on your machine.

COPY raw_transactions
FROM 'C:/Users/Public/online_retail_II_page_1.csv'
WITH (
    FORMAT CSV,
    HEADER TRUE,
    ENCODING 'LATIN1'
);

COPY raw_transactions
FROM 'C:/Users/Public/online_retail_II_page_2.csv'
WITH (
    FORMAT CSV,
    HEADER TRUE,
    ENCODING 'LATIN1'
);


-- STEP 3: VALIDATE DATA IMPORT
-- ------------------------------------------------------------
-- Check the total number of records imported from both files.
--
-- Expected row count: 1,067,371

SELECT COUNT(*) AS total_records
FROM raw_transactions;


-- ============================================================
-- END OF SCRIPT
-- Next Step: Data Cleaning and Data Type Conversion
-- ============================================================
```