-- ============================================================
-- PROJECT: Online Retail II – Data Analysis
-- SCRIPT : 03_validation.sql
-- PURPOSE: Validate data quality and verify cleaning results
-- DATABASE: PostgreSQL
-- ============================================================


-- STEP 1: IDENTIFY DATA QUALITY ISSUES
-- ------------------------------------------------------------
-- Analyze the staging table to identify records affected
-- by different data quality issues.
--
-- Checks performed:
-- 1. Missing customer IDs.
-- 2. Cancelled invoices.
-- 3. Non-positive quantities.
-- 4. Non-positive prices.
-- 5. Invalid or non-product stock codes.
--
-- Note:
-- A single record may have multiple data quality issues.
-- Therefore, individual issue counts should not be added
-- together to calculate the total number of removed records.

SELECT
    COUNT(*) AS total_rows,

    COUNT(*) FILTER (
        WHERE customer_id IS NULL
    ) AS missing_customer,

    COUNT(*) FILTER (
        WHERE invoice LIKE 'C%'
    ) AS cancellations,

    COUNT(*) FILTER (
        WHERE quantity <= 0
    ) AS bad_quantity,

    COUNT(*) FILTER (
        WHERE price <= 0
    ) AS bad_price,

    COUNT(*) FILTER (
        WHERE stock_code !~ '^[0-9]{5}'
    ) AS non_product_codes

FROM stg_transactions;


-- STEP 2: VALIDATE CLEANED DATASET
-- ------------------------------------------------------------
-- Verify the final cleaned dataset by calculating:
--
-- 1. Total number of cleaned transaction records.
-- 2. Number of unique customers.
-- 3. Number of unique invoices.
-- 4. Total revenue generated.
-- 5. Earliest transaction date.
-- 6. Latest transaction date.
--
-- These metrics help confirm that the cleaned dataset
-- is suitable for further business analysis.

SELECT
    COUNT(*) AS clean_rows,

    COUNT(DISTINCT customer_id) AS customers,

    COUNT(DISTINCT invoice) AS invoices,

    ROUND(SUM(revenue), 2) AS total_revenue,

    MIN(invoice_date) AS first_date,

    MAX(invoice_date) AS last_date

FROM clean_transactions;


-- STEP 3: VALIDATION RESULTS
-- ------------------------------------------------------------
-- Expected results based on the current cleaning process:
--
-- Clean Records       : 776,577
-- Unique Customers    : 5,852
-- Unique Invoices     : 36,594
-- Total Revenue       : £17,068,567.97
-- First Transaction  : December 2009
-- Last Transaction   : December 2011
--
-- The date range is checked to ensure that transactions
-- from the complete analysis period are retained.
--
-- If actual results differ from expected results,
-- investigate the import and cleaning steps.


-- ============================================================
-- END OF SCRIPT
-- Next Step: Exploratory Data Analysis (EDA)
-- ============================================================
```