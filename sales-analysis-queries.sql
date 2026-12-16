-- RETAIL SALES ANALYSIS | Adegbola Ademiju
-- SQL dialect: SQLite 3. Open Sales_Analysis_SQL_Evidence.sqlite and run the queries below.
-- The accompanying database is built from sales-prepared.csv and product-costs.csv.
-- Use build-sales-database.py to rebuild it with Python 3 if required.
-- Customer names are omitted from the analytical database.
-- All financial amounts are US dollars (USD).
-- Product-cost percentages are estimates, so net_profit is the source field
-- for estimated product profit, not audited net income.
-- Completed-sales KPIs exclude Returned records. Return shares use all relevant records.

-- Q01. Reconcile the complete source transaction population.
SELECT 'Q01 | Source reconciliation' AS report,
       COUNT(*) AS source_rows,
       COUNT(DISTINCT transaction_id) AS distinct_transaction_ids,
       MIN(source_excel_row) AS first_excel_row,
       MAX(source_excel_row) AS last_excel_row
FROM sales_orders;

-- Q02. Overall outcomes. The recorded Returned share is 48.04%.
SELECT 'Q02 | Order status distribution' AS report,
       status, COUNT(*) AS order_count,
       ROUND(100.0*COUNT(*)/(SELECT COUNT(*) FROM sales_orders),2) AS share_percent
FROM sales_orders GROUP BY status ORDER BY order_count DESC;

-- Q03. Correctly scoped financial KPIs (completed orders only).
SELECT 'Q03 | Completed-order KPIs' AS report,
       COUNT(*) AS completed_orders,
       SUM(sales_revenue) AS revenue,
       SUM(total_cost) AS estimated_cost,
       SUM(net_profit) AS estimated_profit,
       ROUND(100.0*SUM(net_profit)/NULLIF(SUM(sales_revenue),0),2) AS profit_margin_pct
FROM sales_orders WHERE status='Completed';

-- Q04. Returns by product category: prioritise review, not invented reasons.
SELECT 'Q04 | Return rate by product category' AS report,
       product_category, COUNT(*) AS total_orders,
       SUM(CASE WHEN status='Returned' THEN 1 ELSE 0 END) AS returned_orders,
       ROUND(100.0*SUM(CASE WHEN status='Returned' THEN 1 ELSE 0 END)/COUNT(*),2) AS return_rate_pct
FROM sales_orders GROUP BY product_category
ORDER BY return_rate_pct DESC, total_orders DESC;

-- Q05. True chronological monthly sales view, keeping years distinct.
SELECT 'Q05 | Completed sales by calendar month' AS report,
       substr(order_date,1,7) AS year_month, COUNT(*) AS completed_orders,
       SUM(sales_revenue) AS revenue, SUM(total_cost) AS cost, SUM(net_profit) AS profit
FROM sales_orders WHERE status='Completed'
GROUP BY substr(order_date,1,7) ORDER BY year_month;

-- Q06. Return analysis by year - no reason fields were supplied.
SELECT 'Q06 | Yearly completion and return' AS report,
       substr(order_date,1,4) AS order_year,
       COUNT(*) AS total_orders,
       SUM(CASE WHEN status='Completed' THEN 1 ELSE 0 END) AS completed_orders,
       SUM(CASE WHEN status='Returned' THEN 1 ELSE 0 END) AS returned_orders,
       ROUND(100.0*SUM(CASE WHEN status='Returned' THEN 1 ELSE 0 END)/COUNT(*),2) AS returned_pct
FROM sales_orders GROUP BY substr(order_date,1,4) ORDER BY order_year;

-- Q07. Operational exception detection for long recorded delivery intervals.
SELECT 'Q07 | Delivery date outlier review' AS report,
       transaction_id, source_excel_row, product_name, order_date, delivered_date,
       delivery_days, status
FROM sales_orders WHERE delivery_days > 30 OR delivery_days < 0
ORDER BY delivery_days DESC;

-- Q08. Missing fields, invalid statuses, negative values and inconsistent arithmetic.
SELECT 'Q08 | Validation flags' AS report,
       COUNT(*) AS total_rows,
       SUM(CASE WHEN product_name IS NULL OR product_name='' THEN 1 ELSE 0 END) AS missing_products,
       SUM(CASE WHEN status NOT IN ('Completed','Returned') THEN 1 ELSE 0 END) AS invalid_statuses,
       SUM(CASE WHEN delivery_days<0 THEN 1 ELSE 0 END) AS negative_delivery_days,
       SUM(CASE WHEN quantity*unit_price<>sales_revenue THEN 1 ELSE 0 END) AS revenue_math_mismatches,
       SUM(CASE WHEN sales_revenue-total_cost<>net_profit THEN 1 ELSE 0 END) AS profit_math_mismatches
FROM sales_orders;

-- Q09. Products and cost percentages - validate original VLOOKUP source mapping.
SELECT 'Q09 | Costing lookup coverage' AS report,
       COUNT(*) AS orders_checked,
       SUM(CASE WHEN p.product_name IS NULL THEN 1 ELSE 0 END) AS unmatched_products,
       SUM(CASE WHEN ABS(s.total_cost-ROUND(s.sales_revenue*p.cost_percentage,0))>1 THEN 1 ELSE 0 END) AS cost_disagreements_over_one_unit
FROM sales_orders AS s LEFT JOIN product_costs AS p USING(product_name);

-- Q10. Revenue by category - correctly exclude Returned records.
SELECT 'Q10 | Completed revenue by category' AS report,
       product_category,COUNT(*) AS completed_orders,
       SUM(sales_revenue) AS revenue,SUM(net_profit) AS profit
FROM sales_orders WHERE status='Completed' GROUP BY product_category
ORDER BY revenue DESC;

-- Q11. Completed revenue by country.
SELECT 'Q11 | Completed revenue by country' AS report,
       country, COUNT(*) AS completed_orders,
       SUM(sales_revenue) AS revenue, SUM(net_profit) AS profit
FROM sales_orders WHERE status='Completed'
GROUP BY country ORDER BY revenue DESC;

-- Q12. Payment methods - normalise whitespace/casing before grouping.
SELECT 'Q12 | Completed orders by payment method' AS report,
       LOWER(TRIM(payment_method)) AS payment_method_clean,
       COUNT(*) AS completed_orders, SUM(sales_revenue) AS revenue
FROM sales_orders WHERE status='Completed'
GROUP BY LOWER(TRIM(payment_method)) ORDER BY completed_orders DESC;

-- Q13. Product demand and returns, a starting point for targeted review.
SELECT 'Q13 | Returns by product' AS report,
       product_name,COUNT(*) AS all_orders,
       SUM(CASE WHEN status='Returned' THEN 1 ELSE 0 END) AS returned_orders,
       ROUND(100.0*SUM(CASE WHEN status='Returned' THEN 1 ELSE 0 END)/COUNT(*),2) AS returned_pct
FROM sales_orders GROUP BY product_name HAVING COUNT(*)>=5
ORDER BY returned_pct DESC, all_orders DESC;
