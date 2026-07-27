USE SALES;

# Problem 1: Which markets contribute the most revenue?
SELECT * FROM markets;
SELECT * FROM transactions;
SELECT m.markets_name, t.currency, SUM(t.sales_qty) AS total_quantity, SUM(t.sales_amount) AS total_sales
FROM transactions AS t
JOIN markets AS m
On t.market_code = m.markets_code
GROUP BY m.markets_name, t.currency
ORDER BY total_sales DESC;
# Solution 1: (Top 5) Delhi NCR, Mumbai, Ahmedabad, Bhopal and Nagpur 

# Problem 2: Which customers generate the highest revenue?
SELECT * FROM customers;
SELECT * FROM transactions;
SELECT c.custmer_name, c.customer_type, SUM(t.sales_qty) AS total_quantity, SUM(t.sales_amount) AS total_sales
FROM transactions AS t
JOIN customers AS c
On t.customer_code = c.customer_code
GROUP BY c.custmer_name, c.customer_type
ORDER BY total_sales DESC LIMIT 10;
# Solution 2: Electricalsara Stores, Electricalslytical, Excel Stores, Premium Stroes, Nixon, Info Stores, Control, Surge Stores, 
# Acclaimed Stores, Forward Stores.

# Problem 3: Which products generate the highest revenue?
SELECT * FROM transactions;
WITH product_sales AS (
	SELECT product_code, SUM(sales_qty) AS total_sales_quantity, SUM(sales_amount) AS revenue
    FROM transactions
	GROUP BY product_code
), 
by_row_record AS(
	SELECT product_code, total_sales_quantity, revenue, SUM(revenue) OVER(ORDER BY revenue DESC) *100 / SUM(revenue) OVER() AS cum_percent_revenue,
	ROW_NUMBER() OVER() AS Sr_num, ROW_NUMBER() OVER() * 100/ COUNT(*) OVER() AS cum_percent_product
    FROM product_sales
)
SELECT product_code, total_sales_quantity, revenue, cum_percent_revenue, cum_percent_product
FROM by_row_record
WHERE cum_percent_revenue >= 80
ORDER BY revenue DESC LIMIT 1;
# SOLUTION 3: Pareto Principle (80-20) rule verified

# Problem 4: Which market has the highest average transaction value?
SELECT * FROM markets;
SELECT * FROM transactions;
WITH per_market_revenue AS(
	SELECT m.markets_name AS markets_name, SUM(t.sales_qty) AS total_quantity, AVG(t.sales_amount) AS avg_total_sales
	FROM transactions AS t
	JOIN markets AS m
	On t.market_code = m.markets_code
	GROUP BY m.markets_name
	ORDER BY avg_total_sales DESC
)
SELECT *
FROM per_market_revenue;
# SOLUTION 4: Lucknow

# Problem 5: Revenue trend month by month in 2020
SELECT * FROM transactions;
SELECT * FROM date;
WITH sales_by_month AS(
SELECT MONTH(d.date) AS month_num, d.month_name AS Month, SUM(t.sales_amount) as Total_sales
FROM date AS d
JOIN transactions AS t
ON d.date = t.order_date
WHERE d.year = 2020
GROUP BY d.month_name, MONTH(d.date)
),
sales_comp AS(
SELECT *, LAG(Total_sales) OVER(ORDER BY month_num) AS Prev_month_sales
FROM sales_by_month
)
SELECT *, (Total_sales - Prev_month_sales)*100/Prev_month_sales AS Growth_perc
FROM sales_comp;
# SOLUTION 5: Jan -> Feb grows, then growth declines, steeply from May to June

# Problem 6: Which markets are growing fastest?
SELECT * FROM markets;
SELECT * FROM transactions;
WITH market_per_month_revenue AS (
SELECT m.markets_name as Market, MONTH(t.order_date) AS month_num , SUM(t.sales_qty) AS total_quantity, SUM(t.sales_amount) AS total_sales
FROM transactions AS t
JOIN markets AS m
On t.market_code = m.markets_code
GROUP BY m.markets_name, MONTH(t.order_date)
),
market_prev_month_revenue AS (
SELECT *, LAG(total_sales) OVER(PARTITION BY Market ORDER BY month_num) as Prev_month_revenue
FROM market_per_month_revenue
), 
market_by_growth AS (
SELECT *, (total_sales - Prev_month_revenue)*100 /Prev_month_revenue as Growth_percent
FROM market_prev_month_revenue
)
# Normal by avg revenue
-- SELECT Market, ROUND(AVG(total_sales),2) AS avg_total_sales, ROUND(AVG(Growth_percent),2) AS avg_Growth_percent
-- FROM market_by_growth
-- GROUP BY Market
-- ORDER BY avg_total_sales ASC, avg_Growth_percent DESC

-- By forming pivot table
SELECT Market, 
SUM(CASE WHEN month_num = 1 THEN total_sales END) AS Jan,
SUM(CASE WHEN month_num = 2 THEN total_sales END) AS Feb,
SUM(CASE WHEN month_num = 3 THEN total_sales END) AS Mar,
SUM(CASE WHEN month_num = 4 THEN total_sales END) AS Apr,
SUM(CASE WHEN month_num = 5 THEN total_sales END) AS May,
SUM(CASE WHEN month_num = 6 THEN total_sales END) AS Jun,
SUM(CASE WHEN month_num = 7 THEN total_sales END) AS Jul,
SUM(CASE WHEN month_num = 8 THEN total_sales END) AS Aug,
SUM(CASE WHEN month_num = 9 THEN total_sales END) AS Sept,
SUM(CASE WHEN month_num = 10 THEN total_sales END) AS Oct,
SUM(CASE WHEN month_num = 11 THEN total_sales END) AS Nov,
SUM(CASE WHEN month_num = 12 THEN total_sales END) AS Decem
FROM market_by_growth
GROUP BY Market;

-- SOLUTION 6: Fastest growing markets are - Bengaluru, Bhubaneshwar. Alongside, these have the lowest average revenue per month.
-- So, They should be monitored for an emerging city, otherwise, the growth are seen in Lucknow, Hyderabad, Patna, Chennai, kochi. 

# Problem 7: Top Product in Every Market
SELECT * FROM markets, products, transactions;
SELECT * FROM customers;

WITH market_transaction AS (
	SELECT * FROM transactions AS t
	JOIN markets AS m
    ON t.market_code = m.markets_code
),
product_market AS(
SELECT markets_name, markets_code, product_code, SUM(sales_amount) AS Total_sales_per_product,
DENSE_RANK() OVER(PARTITION BY markets_name ORDER BY SUM(sales_amount) DESC) AS SrNo
FROM market_transaction 
GROUP BY markets_name, markets_code, product_code
) 
SELECT * FROM product_market
WHERE SrNo = 1
ORDER BY markets_code;

-- SOLUTON 7: Prod - 319, 318, 318, 318, 316, 324, 024, ... in order of Market_Code

# Problem 8: Top Customer in Every Market
WITH market_transaction_customer AS (
	SELECT t.market_code, m.markets_name, t.customer_code, c.custmer_name, SUM(t.sales_amount) AS Total_sales
    FROM transactions AS t
	JOIN markets AS m
    ON t.market_code = m.markets_code
    JOIN customers as c
    ON t.customer_code = c.customer_code
    GROUP BY t.market_code, m.markets_name, t.customer_code, c.custmer_name
),
top_customers AS (
	SELECT *, DENSE_RANK() OVER(PARTITION BY market_code ORDER BY Total_sales DESC) AS SrNo
    FROM market_transaction_customer
)
SELECT * FROM top_customers
WHERE SrNo = 1;

-- SOLUTION 8: Top customers are - Electricalsara Stores, Electricalslytical, Excel Stores, Surge Stores, Modular, Leader, Epic Stores, 
-- Acclaimed Stores, Elite, Insight, Control, Info Stores, Flawless Stores - ordered by the highest sales markets desc

# Problem 9: Markets Performing Below Average
WITH market_trans AS (
	SELECT t.market_code, m.markets_name, SUM(t.sales_amount) AS total_sale_amount
	FROM transactions AS t
	JOIN markets AS m
	ON t.market_code = m.markets_code
	GROUP BY t.market_code, m.markets_name
),
makret_below_avg AS (
	SELECT *, AVG(total_sale_amount) OVER() AS avg_total_sales
	FROM market_trans
)
SELECT * FROM makret_below_avg
WHERE total_sale_amount < avg_total_sales;
-- SOLUTION 9 : Chennai, Kanpur, Bengaluru, Bhopal, Lucknow, Patna, Kochi, Nagpur, Surat, Bhopal, Hyderabad and Bhubaneshwar 
-- performed below Average.

# Problem 10: Revenue Contribution %
WITH market_trans AS (
	SELECT t.market_code, m.markets_name, SUM(t.sales_amount) AS total_sale_amount
	FROM transactions AS t
	JOIN markets AS m
	ON t.market_code = m.markets_code
	GROUP BY t.market_code, m.markets_name
)
SELECT * , ROUND(total_sale_amount*100/(SELECT SUM(sales_amount) FROM transactions),2) AS contribution_in_sales
FROM market_trans
ORDER BY contribution_in_sales DESC;
-- SOLUTION 10: Delhi, Mumbai and Ahmedabad dominates the revenue contribution (~80%) while 
-- Hyderabad, Patna, Lucknow, Surat, Bhubaneshwar, Bengaluru contribute less than 1%. 

# Challenge 11 - Find products sold in every market.
WITH market_transaction_customer AS (
	SELECT t.product_code, m.markets_name 
    FROM transactions AS t
	JOIN markets AS m
    ON t.market_code = m.markets_code
)
-- SELECT product_code, markets_name, COUNT(*) OVER (PARTITION BY product_code) AS sold_in_markets
-- FROM market_transaction_customer
-- GROUP BY product_code, markets_name;
SELECT product_code, COUNT(DISTINCT markets_name) AS sold_in_markets
FROM market_transaction_customer
GROUP BY product_code
ORDER BY sold_in_markets DESC;

-- SOLUTION 11: The maximum a product was bought was in 12 markets - PROD 105 followed by PROD - 113,131 in 11 markets and PROD 106,117,121,261 
-- 10 Markets. Though there was no such product found that was sold in all 15 markets.

# Challenge 12 : Find customers who purchased in more than one market.
WITH market_customer AS (
	SELECT c.custmer_name, t.market_code
    FROM transactions AS t
	JOIN customers AS c
    ON t.customer_code = c.customer_code
)
SELECT custmer_name, COUNT(DISTINCT market_code) AS purchased_in_markets
FROM market_customer
GROUP BY custmer_name
HAVING purchased_in_markets > 1
ORDER BY purchased_in_markets DESC;
-- SOLUTION 12: Every customers purchased in more than 1 market. There eas no customer who purchased only from a single market.

# Challenge 13: Find the longest revenue growth streak month over month. 
WITH date_sales AS(
	SELECT d.cy_date, d.year, month(d.cy_date) AS month, SUM(t.sales_amount) AS total_sales
	FROM transactions AS t
	JOIN date AS d
	ON t.order_date = d.date
	GROUP BY d.cy_date, d.year, month
    ORDER BY d.year ASC, month ASC
),
date_sales_lag AS(
	SELECT *, LAG(total_sales) OVER(ORDER BY year ASC, month ASC) AS prev_month_sales
	FROM date_sales
),
date_sales_growth AS (
	SELECT *, ROUND((total_sales - prev_month_sales)*100/ prev_month_sales, 2) AS growth_per_month
	FROM date_sales_lag
),
date_sales_growth_flag AS (
	SELECT *, CASE WHEN growth_per_month > 0 THEN 1 ELSE 0 END AS growth_flag
	FROM date_sales_growth
), 
row_date_sales AS(
SELECT *, ROW_NUMBER() OVER() AS RN
FROM date_sales_growth_flag
), 
island AS ( 
	SELECT * , ROW_NUMBER() OVER() AS RN1
	FROM row_date_sales
	WHERE growth_flag = 1
),
streak AS (
SELECT *, RN-RN1 AS island_no
FROM island
)
-- SELECT island_no, COUNT(*)
-- FROM streak
-- GROUP BY island_no;

SELECT MIN(cy_date) AS start_date, MAX(cy_date) AS end_date, COUNT(*) AS max_streak
FROM streak
GROUP BY island_no
ORDER BY max_streak DESC ;
-- SOLUTION 13: The longest growth streak was of 3 months from June 2018 - Aug 2018.

# Challenge 14: For each market, find Top 3 products by revenue
WITH market_transaction AS (
	SELECT * FROM transactions AS t
	JOIN markets AS m
    ON t.market_code = m.markets_code
),
product_market AS(
SELECT markets_name, markets_code, product_code, SUM(sales_amount) AS Total_sales_per_product,
DENSE_RANK() OVER(PARTITION BY markets_code ORDER BY SUM(sales_amount) DESC) AS SrNo
FROM market_transaction 
GROUP BY markets_name, markets_code, product_code
) 
SELECT markets_name, product_code, Total_sales_per_product, SrNo
FROM product_market
WHERE SrNo < 4
ORDER BY markets_code ASC, SrNo ASC;

-- SOLUTION 14: The top 3 prducts for every markets are :
-- DELHI NCR - PROD 316, 324, 329
-- Kanpur - PROD 324, 040, 298
-- ...
