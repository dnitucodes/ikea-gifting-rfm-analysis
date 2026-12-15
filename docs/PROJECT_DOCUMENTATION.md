# Project Documentation

Customer analytics and RFM segmentation for a UK online gift retailer (case study).

This document explains how the project is built, what each field means and how the numbers were calculated. For the findings, see the main [README](../README.md).

---

## 1. Overview

| | |
|---|---|
| **Goal** | Find the customers who bring in most of the revenue and the ones who have stopped buying |
| **Method** | RFM segmentation (Recency, Frequency, Monetary) plus a 90-day churn flag |
| **Period** | 1 Dec 2009 to 9 Dec 2011 |
| **Tools** | PostgreSQL, Python (pandas, matplotlib), Power BI |
| **Output** | 3-page Power BI dashboard, cleaned dataset, segment summary |

This is a fictional case study created for a portfolio.

## 2. Data source

[Online Retail II](https://archive.ics.uci.edu/dataset/502/online+retail+ii) from the UCI Machine Learning Repository. It holds transactions of a UK-based online retailer that sells gift and home-decor items, many of its buyers being wholesalers.

The data came as two CSV files (1,067,371 rows together). The files overlap for 1-9 Dec 2010, and are LATIN1 encoded.

### Raw columns

| Column | Meaning |
|---|---|
| Invoice | Invoice number. Starts with `C` if the order was cancelled |
| StockCode | Product code |
| Description | Product name |
| Quantity | Units bought |
| InvoiceDate | Date and time of the order (`dd-mm-yyyy hh:mm`) |
| Price | Unit price in GBP |
| Customer ID | Customer number (empty for about 23% of rows) |
| Country | Country of the customer |

## 3. Pipeline

```
2 CSV files  ->  PostgreSQL  ->  clean_transactions.csv  ->  Python notebook  ->  ikea_gifting_flat.csv  ->  Power BI
              (load + clean)        (export)               (RFM + segments)        (one flat table)       (dashboard)
```

| Step | Where | File |
|---|---|---|
| 1. Load raw data | PostgreSQL | `sql/01_load_raw.sql` |
| 2. Clean | PostgreSQL | `sql/02_clean.sql` |
| 3. Validate | PostgreSQL | `sql/03_validation.sql` |
| 4. RFM, segments, churn | Python | `notebooks/IKEA_Gifting_RFM_Analysis.ipynb` |
| 5. Dashboard | Power BI | `dashboard/ikea_gifting_dashboard.pbix` |

## 4. Data cleaning rules

| Rule | Why | Rows affected |
|---|---|---|
| Remove rows with no customer ID | RFM works per customer | 243,007 |
| Remove cancellations (invoice starts with `C`) | Only real sales are analysed | 19,494 |
| Remove quantity of 0 or less | Returns and bad entries | 22,950 |
| Remove price of 0 or less | Free items and bad entries | 6,207 |
| Keep only 5-digit stock codes | Drops postage, fees and manual entries (POST, DOT, M, ADJUST...) | 6,093 |
| Remove exact duplicate rows | Duplicates (including the file overlap) | handled by `DISTINCT` |

A row can break more than one rule, so the counts overlap.

| | Rows | Customers | Invoices | Revenue |
|---|---|---|---|---|
| Raw | 1,067,371 | | | |
| **Clean** | **776,577** | **5,852** | **36,594** | **£17,068,567.97** |

## 5. Methodology

### RFM

| Metric | Definition |
|---|---|
| **Snapshot date** | Last transaction date + 1 day (10 Dec 2011) |
| **Recency** | Days between the snapshot date and the customer's last purchase |
| **Frequency** | Number of distinct invoices |
| **Monetary** | Total revenue (quantity x price) |

Each metric is scored from 1 to 5 using quintiles (5 = best). Recency is reversed, because fewer days is better. Frequency is ranked before scoring, because many customers have only one order.

### Segments

Rules are checked from top to bottom, and the first match wins.

| Segment | Rule | Meaning |
|---|---|---|
| Champions | R ≥ 4, F ≥ 4, M ≥ 4 | Best customers on every measure |
| Loyal | R ≥ 3 and F ≥ 3 | Recent and frequent buyers |
| New | R ≥ 4 and 1 invoice | Bought recently, only once |
| At Risk | R ≤ 2 and F ≥ 3 | Used to buy often, gone quiet |
| Lost | R = 1 and F ≤ 2 | Long inactive, bought rarely |
| Needs Attention | Everyone else | In-between customers |

### Churn

A customer is **churned** if `recency > 90` days. It is a point-in-time flag as of 10 Dec 2011, and it is separate from the segment. A Loyal customer can still be flagged as churned.

## 6. Final dataset: `ikea_gifting_flat.csv`

One row per transaction (776,577 rows, 17 columns). Customer-level fields are repeated on every row of that customer.

| Column | Type | Meaning |
|---|---|---|
| invoice | text | Invoice number |
| invoice_date | date | Order date |
| customer_id | text | Customer number |
| revenue | number | Quantity x price for the row |
| month_start | date | First day of the order's month |
| year | whole number | Order year |
| month_num | whole number | Month number (1-12), used for sorting |
| month_name | text | Month short name (Jan, Feb...) |
| country | text | Customer's most-used country |
| segment | text | RFM segment |
| churned | whole number | 1 = churned, 0 = active |
| recency | whole number | Days since last purchase |
| frequency | whole number | Distinct invoices |
| monetary | number | Customer's total spend |
| r_score, f_score, m_score | whole number | Scores from 1 to 5 |

## 7. Dashboard guide

The dashboard has one data table, `flat`, and three pages.

| Page | Contents |
|---|---|
| **Home** | Title, short description, navigation buttons, 3 key insights |
| **Business Overview** | 5 KPI cards, monthly revenue, 2010 vs 2011, top 10 countries, churn by country |
| **RFM Analysis** | Revenue share (donut), customers by segment, segment summary table, churn by segment |

**Slicers** (Business Overview and RFM Analysis): Year, Segment and Country. The **Clear** button resets them all. The Year slicer does not affect the 2010 vs 2011 chart, so both lines always show.

### Measures

| Measure | Formula |
|---|---|
| Total Revenue | `SUM(flat[revenue])` |
| Total Orders | `DISTINCTCOUNT(flat[invoice])` |
| Total Customers | `DISTINCTCOUNT(flat[customer_id])` |
| Avg Order Value | `DIVIDE([Total Revenue], [Total Orders])` |
| Churned Customers | `CALCULATE(DISTINCTCOUNT(flat[customer_id]), flat[churned] = 1)` |
| Churn % | `DIVIDE([Churned Customers], [Total Customers])` |
| Revenue Share % | `DIVIDE([Total Revenue], CALCULATE([Total Revenue], REMOVEFILTERS(flat[segment])))` |

Calculated column: `Month Label = FORMAT(flat[month_start], "mmm yy")`, sorted by `month_start`, used on the monthly revenue chart.

## 8. Validation

Numbers that should match at every stage:

| Check | Expected |
|---|---|
| Raw rows in PostgreSQL | 1,067,371 |
| Clean rows | 776,577 |
| Customers | 5,852 |
| Invoices | 36,594 |
| Total revenue | £17,068,567.97 |
| Churn rate | 50.7% |
| Flat table shape | (776577, 17) |
| Champions (segment = Champions) | 1,291 customers, £11.65M revenue |

## 9. Assumptions and limitations

- Rows without a customer ID are excluded, because RFM needs a customer. This is the biggest assumption.
- Wholesale and retail buyers cannot be separated, so a few very large customers skew spend and country rankings.
- The 90-day churn rule is a simple cut-off, not a prediction model.
- Dec 2011 has data only until the 9th.
- "New customers" in 2010 are overstated, because customers who first bought before Dec 2009 cannot be identified.
- Churn and customer counts are snapshots as of 10 Dec 2011.
- The segment rules are a judgement call. Different cut-offs would move some customers between segments.

## 10. How to reproduce

1. Download the Online Retail II data from UCI (two CSV files).
2. In PostgreSQL, run `sql/01_load_raw.sql` (update the file paths), then `02_clean.sql` and `03_validation.sql`.
3. Export `clean_transactions` to `clean_transactions.csv`.
4. Put the CSV next to the notebook and run **Kernel > Restart & Run All**. This creates `ikea_gifting_flat.csv` and `segment_summary.csv`.
5. Open the `.pbix` file in Power BI Desktop and refresh the data source to point to `ikea_gifting_flat.csv`.
