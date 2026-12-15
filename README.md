# Who are the customers worth keeping? RFM & churn analysis

A portfolio project using SQL, Python and Power BI on a UK online gift retailer's transactions (Dec 2009 to Dec 2011).

> This is a case study built for a portfolio. It's not a real engagement with any company.

## The question
A marketing team would want to know two things: **which customers bring in most of the money**, and **which ones have quietly stopped buying**. Spending on retention often runs on guesswork, so this project puts numbers on it.

## What the data shows
| Segment | Customers | % of customers | % of revenue | Churned |
|---|---|---|---|---|
| Champions | 1,291 | 22.1% | **68.3%** | 0% |
| Loyal | 1,392 | 23.8% | 15.1% | 31% |
| At Risk | 828 | 14.1% | 9.3% | 100% |
| Needs Attention | 1,210 | 20.7% | 4.7% | 67% |
| Lost | 889 | 15.2% | 2.1% | 100% |
| New | 242 | 4.1% | 0.5% | 0% |

What stood out:

- **About a fifth of customers bring in two thirds of the revenue.** Losing even a few Champions would hurt. A Champion is worth roughly £9,000 on average, against about £1,860 for a Loyal customer.
- **Half of all customers (50.7%) haven't bought in 90+ days.** That sounds alarming, but the 90-day rule is applied over a two-year window, so it looks harsher than it probably is.
- **Sales peak every autumn.** September to November reaches about £1.1M a month in both years, against £450-680k in a normal month.
- **Revenue was flat year over year (about -1%), but new customers roughly halved.** Growth is leaning on people who already shop here.
- **The UK is about 84% of revenue.** Among countries with at least 20 customers, France and Germany have the lowest churn (about 34-35%) and the Netherlands the highest (73%, but on only 22 customers, so it's a hint rather than a conclusion).

## Suggested action per segment
- **Champions:** look after them. Early access to new ranges, loyalty perks.
- **Loyal:** nudge them before they drift. 31% have already gone quiet.
- **At Risk:** biggest win-back opportunity (£1.59M in past revenue). Worth testing a personalised offer.
- **Needs Attention:** try to get a second or third order with bundles.
- **New:** a good onboarding email and a reason to come back.
- **Lost:** cheap reactivation email only. They're 2% of revenue, so not worth much spend.

## How it was built
1. **SQL (PostgreSQL):** both CSVs loaded and cleaned (`sql/`).
2. **Python (pandas):** Recency, Frequency and Monetary calculated per customer, scored 1 to 5, then grouped into segments (`notebooks/`).
3. **Power BI:** a 3-page dashboard (`dashboard/`).

### Cleaning
Out of 1,067,371 rows, 776,577 were kept (about 27% removed).

| Issue | Rows |
|---|---|
| No customer ID | 243,007 |
| Cancellations (invoice starts with C) | 19,494 |
| Quantity of 0 or less | 22,950 |
| Price of 0 or less | 6,207 |
| Non-product codes (POST, DOT, M, ADJUST...) | 6,093 |

These overlap, so they don't add up to the number removed. Rows without a customer ID were dropped because RFM only works per customer. That's the biggest assumption in the project.

### RFM and churn
- Snapshot date = last transaction date + 1 day. Today's date isn't used because the data ends in 2011 and everyone would look inactive.
- Recency = days since last purchase, Frequency = number of distinct invoices, Monetary = total spend.
- Each is split into 5 equal groups. The segment rules are in the notebook.
- Churned = no purchase in the last 90 days. It's a separate flag from the segment, so a "Loyal" customer can still be flagged as churned.

## Limitations
- Wholesale and retail buyers can't be told apart, so a few very large customers skew spend and country rankings (Ireland is 2nd by revenue but from only 3 customers).
- Churn is a fixed 90-day cut-off as of 10 Dec 2011, not a model.
- Dec 2011 only has data until the 9th, so the dip at the end of the charts isn't a real drop.
- "New customers" in 2010 are overstated, since anyone who first bought before Dec 2009 can't be seen.
- Churn doesn't change with the Year slicer because it's a snapshot.

## What's next
Try a simple model to predict which customers are likely to churn, instead of using a fixed 90-day rule.

## Files
```
sql/         01_load_raw, 02_clean, 03_validation
notebooks/   RFM notebook
rfm output/ikea_gifting_flat.zip
dashboard/   ikea_gifting_dashboard.pbix
docs/        business requirements document
images/      dashboard screenshots
```

## Dashboard
![Home](images/HOME.png)
![Business Overview](images/overview.png)
![RFM Analysis](images/rfm.png)

## Data
[Online Retail II](https://archive.ics.uci.edu/dataset/502/online+retail+ii), UCI Machine Learning Repository.

## About
**NITU KUMARI** | Aspiring Data Analyst.
