# Retail Sales Performance & Business Insights

I analysed **560 retail transactions** using Excel and SQL to identify priorities for product margins, returns and sales planning. My clearest finding was that **Groceries ranked fourth for revenue but second for estimated profit**, showing why a sales ranking alone can miss useful business questions.

[Read the interactive case study](https://adegbola-ademiju-portfolio.vercel.app/projects/retail-sales.html) · [Visit my portfolio](https://adegbola-ademiju-portfolio.vercel.app/)

## Four decisions the analysis informs

### 1. Compare estimated profit with sales

Books and Groceries contributed **55.61% of estimated profit from 42.80% of revenue**. Their estimated margins were 45.73% and 45.16%, above the overall 35.01%. Groceries generated $136,602 in completed revenue and $61,683 in estimated profit. I would check actual product costs first, then review demand and stock availability. These results identify a useful investigation, but they do not establish a stock shortage.

### 2. Start the returns investigation with Home Decor

Home Decor had **53 of 95 records marked Returned**, giving it the highest recorded category return share at **55.79%**. I would collect return reasons and refund amounts, then examine products and deliveries. Status labels alone do not explain why items were returned or what the returns cost the business.

### 3. Compare countries on more than revenue

Nigeria led completed revenue at **$186,452**. The United Kingdom ranked third for revenue but second for estimated profit at **$56,743**. I would validate the location labels, product mix and fulfilment costs before recommending investment.

### 4. Investigate the December peaks

December led revenue in both recorded years: **$49,173 in 2024** and **$48,300 in 2025**. I kept the years separate and would examine more history, promotions and stock records before forecasting. Two peaks are a useful clue, but they do not prove that the pattern will repeat.

## Dashboard and measurement scope

![Sales dashboard showing completed revenue, estimated profit, category results, recorded returns and separate monthly trends for 2024 and 2025](sales-performance-dashboard.png)

*This preview is a portfolio redesign of my Excel and SQL results. The original Excel workbook is available below.*

| Measure | Result |
|---|---:|
| Completed transactions | 291 |
| Completed-sales revenue | $777,888 |
| Estimated profit | $272,337 |
| Estimated profit margin | 35.01% |
| Records marked Returned | 269 of 560 |
| Recorded returned share | 48.04% |

Financial values are in **US dollars (USD)** and cover completed transactions only. Estimated profit equals revenue less the workbook’s estimated product costs. Margin is total estimated profit divided by total revenue, rather than an average of category margins. Return shares include all records in the relevant group.

## How I prepared and checked the data

I used Excel PivotTables, charts and slicers to explore performance, and SQL queries to compare categories, locations and calendar months and check the totals.

- Retained all **560 records**, with no missing required fields or duplicate source records found.
- Standardised payment grouping so **two `Credit card` entries** were treated as the same method as `Credit Card`.
- Checked dates, order statuses, quantity × unit price, product-cost lookup coverage and profit arithmetic.
- Flagged one **183-day delivery interval** for review rather than assuming it was wrong.
- Kept returned records in the outcome analysis while excluding them from completed-sales financial totals.

## Explore the files

| File | What to inspect |
|---|---|
| [Excel workbook](sales_data%20PROJECT%20001%20Completed.xlsm) | Excel dashboard, source tables and calculations |
| [Dashboard PDF](sales-performance-dashboard.pdf) | Shareable overview of the findings |
| [Country map PNG](sales-country-map-labelled.png) / [PDF](sales-country-map-labelled.pdf) | Labelled revenue comparison and Antarctica callout |
| [SQL queries](sales-analysis-queries.sql) | Reconciliation, financial and operational checks |
| [Aggregate results CSV](sales-analysis-summary.csv) | Category, location and monthly results |
| [SQL evidence database](Sales_Analysis_SQL_Evidence.sqlite) | Tables used by the queries |
| [Prepared sales](sales-prepared.csv) / [Product costs](product-costs.csv) | Inputs for rebuilding the database |
| [Python database builder](build-sales-database.py) | Optional reproducibility script |
| [Optional Power BI project](retail-sales-powerbi-project.zip) | Native report project with an opening guide |

### Reproduce the analysis

Download the workbook to explore its Excel reporting. For the SQL analysis, open `Sales_Analysis_SQL_Evidence.sqlite` in a **SQLite 3** tool and run the numbered queries in `sales-analysis-queries.sql`. Compare the outputs with the aggregate CSV, keeping completed-sales financials separate from all-record return counts.

**Excel viewing note:** Select one year at a time for monthly comparisons because the original month charts combine selected years. The workbook’s “Net Profit” label means estimated product profit. The saved “Vs LM” values in the all-month view are not used as evidence of monthly growth, and slicer connections vary by visual.

The optional Python builder recreates the database from `sales-prepared.csv` and `product-costs.csv` using standard Python.

For Power BI, extract the whole ZIP and open `RetailSales.pbip` inside `RetailSalesPowerBI`. Refresh and visual rendering still require Power BI Desktop verification. The dashboard preview above was rebuilt from Excel and SQL results, rather than exported from Power BI.

## Limits and next steps

This is an independent portfolio analysis. Product-cost percentages are modelling assumptions, and the estimates do not include verified overhead or refund costs. Dataset provenance and geographic labels need checking, including **Antarctica**, a continent recorded against **$14,425 from 7 completed orders**. It remains visible in the map’s amber callout.

The recommendations are proposed investigations. They have not been implemented or measured as business improvements. My next step would be to validate costs and location labels, collect return reasons, and test the findings against more sales and inventory history.

**Adegbola Ademiju** · [LinkedIn](https://www.linkedin.com/in/adegbolaademiju/) · [Portfolio](https://adegbola-ademiju-portfolio.vercel.app/)
