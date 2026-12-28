-- ==========================================
-- PROJECT: E-COMMERCE SALES ANALYSIS
-- DATABASE: vrinda_store
-- TOOL: MySQL 8.0
-- ==========================================


CREATE DATABASE vrinda_store;

USE vrinda_store;

SELECT DATABASE();

USE vrinda_store;

CREATE TABLE vrinda_sales_raw (
    `index` INT,
    order_id VARCHAR(50),
    cust_id VARCHAR(50),
    gender VARCHAR(20),
    age VARCHAR(20),
    order_date VARCHAR(30),
    status VARCHAR(30),
    channel VARCHAR(50),
    sku VARCHAR(50),
    category VARCHAR(100),
    size VARCHAR(20),
    qty VARCHAR(20),
    currency VARCHAR(10),
    amount VARCHAR(30),
    ship_city VARCHAR(100),
    ship_state VARCHAR(100),
    ship_postal_code VARCHAR(20),
    ship_country VARCHAR(50),
    b2b VARCHAR(10)
);

SELECT COUNT(*) AS total_records
FROM vrinda_sales_raw;

SELECT *
FROM vrinda_sales_raw
LIMIT 10;

DESCRIBE vrinda_sales_raw;


SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT `index`) AS unique_index_values
FROM vrinda_sales_raw;

SELECT
    order_id,
    COUNT(*) AS occurrences
FROM vrinda_sales_raw
GROUP BY order_id
HAVING COUNT(*) > 1
ORDER BY occurrences DESC
LIMIT 10;

SELECT
    `index`,
    COUNT(*) AS occurrences
FROM vrinda_sales_raw
GROUP BY `index`
HAVING COUNT(*) > 1;

SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT `index`) AS unique_indexes
FROM vrinda_sales_raw;



SELECT
    SUM(CASE WHEN order_id IS NULL OR TRIM(order_id) = '' THEN 1 ELSE 0 END) AS missing_order_id,
    SUM(CASE WHEN cust_id IS NULL OR TRIM(cust_id) = '' THEN 1 ELSE 0 END) AS missing_cust_id,
    SUM(CASE WHEN gender IS NULL OR TRIM(gender) = '' THEN 1 ELSE 0 END) AS missing_gender,
    SUM(CASE WHEN age IS NULL OR TRIM(age) = '' THEN 1 ELSE 0 END) AS missing_age,
    SUM(CASE WHEN order_date IS NULL OR TRIM(order_date) = '' THEN 1 ELSE 0 END) AS missing_date,
    SUM(CASE WHEN category IS NULL OR TRIM(category) = '' THEN 1 ELSE 0 END) AS missing_category,
    SUM(CASE WHEN amount IS NULL OR TRIM(amount) = '' THEN 1 ELSE 0 END) AS missing_amount
FROM vrinda_sales_raw;

#Check inconsistent values in Gender

SELECT
    gender,
    COUNT(*) AS total_records
FROM vrinda_sales_raw
GROUP BY gender
ORDER BY total_records DESC;

#Clean the Gender column

SET SQL_SAFE_UPDATES = 0;

UPDATE vrinda_sales_raw
SET gender = CASE
    WHEN UPPER(TRIM(gender)) IN ('W', 'WOMEN') THEN 'Women'
    WHEN UPPER(TRIM(gender)) IN ('M', 'MEN') THEN 'Men'
    ELSE gender
END;


SELECT
    gender,
    COUNT(*) AS total_records
FROM vrinda_sales_raw
GROUP BY gender;

#Clean the Quantity column

SELECT
    qty,
    COUNT(*) AS total_records
FROM vrinda_sales_raw
GROUP BY qty
ORDER BY total_records DESC;


UPDATE vrinda_sales_raw
SET qty = CASE
    WHEN LOWER(TRIM(qty)) = 'one' THEN '1'
    WHEN LOWER(TRIM(qty)) = 'two' THEN '2'
    ELSE TRIM(qty)
END;


SELECT
    qty,
    COUNT(*) AS total_records
FROM vrinda_sales_raw
GROUP BY qty
ORDER BY CAST(qty AS UNSIGNED);

#Check the Date column


SELECT
    order_date
FROM vrinda_sales_raw
LIMIT 10;

SELECT
    MIN(order_date) AS first_date,
    MAX(order_date) AS last_date
FROM vrinda_sales_raw;

#Convert the Date column


SELECT
    COUNT(*) AS total_records,
    SUM(
        STR_TO_DATE(order_date, '%d-%m-%Y') IS NULL
    ) AS invalid_dates
FROM vrinda_sales_raw;

#Check the Amount column
SELECT
    amount,
    COUNT(*) AS total_records
FROM vrinda_sales_raw
GROUP BY amount
ORDER BY total_records DESC
LIMIT 10;


SELECT
    COUNT(*) AS total_records,
    SUM(
        amount IS NULL
        OR TRIM(amount) = ''
        OR TRIM(amount) NOT REGEXP '^[0-9]+(\\.[0-9]+)?$'
    ) AS invalid_amounts
FROM vrinda_sales_raw;

#Create the cleaned table


CREATE TABLE vrinda_sales_clean AS
SELECT
    `index`,
    order_id,
    cust_id,
    TRIM(gender) AS gender,
    CAST(age AS UNSIGNED) AS age,
    STR_TO_DATE(order_date, '%d-%m-%Y') AS order_date,
    TRIM(status) AS status,
    TRIM(channel) AS channel,
    sku,
    TRIM(category) AS category,
    TRIM(size) AS size,
    CAST(qty AS UNSIGNED) AS qty,
    currency,
    CAST(amount AS DECIMAL(10,2)) AS amount,
    TRIM(ship_city) AS ship_city,
    TRIM(ship_state) AS ship_state,
    ship_postal_code,
    ship_country,
    TRIM(b2b) AS b2b
FROM vrinda_sales_raw;


SELECT COUNT(*) AS total_records
FROM vrinda_sales_clean;

DESCRIBE vrinda_sales_clean;

#Final data validation

SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT `index`) AS unique_records,
    MIN(order_date) AS first_order_date,
    MAX(order_date) AS last_order_date,
    SUM(amount) AS total_sales
FROM vrinda_sales_clean;

#Exploratory Data Analysis (EDA)

#Calculate total sales and total orders

SELECT
    SUM(amount) AS total_revenue,
    COUNT(DISTINCT order_id) AS total_orders,
    SUM(qty) AS total_quantity_sold,
    ROUND(AVG(amount), 2) AS average_sales_per_row
FROM vrinda_sales_clean;

#Calculate Average Order Value (AOV)

SELECT
    ROUND(
        SUM(amount) / COUNT(DISTINCT order_id),
        2
    ) AS average_order_value
FROM vrinda_sales_clean;

#Monthly sales analysis

SELECT
    MONTH(order_date) AS month_number,
    MONTHNAME(order_date) AS month_name,
    ROUND(SUM(amount), 2) AS monthly_revenue,
    COUNT(DISTINCT order_id) AS total_orders
FROM vrinda_sales_clean
GROUP BY
    MONTH(order_date),
    MONTHNAME(order_date)
ORDER BY month_number;

#Sales by gender
SELECT
    gender,
    COUNT(DISTINCT order_id) AS total_orders,
    SUM(qty) AS total_quantity,
    ROUND(SUM(amount), 2) AS total_revenue,
    ROUND(
        SUM(amount) * 100 /
        (SELECT SUM(amount) FROM vrinda_sales_clean),
        2
    ) AS revenue_percentage
FROM vrinda_sales_clean
GROUP BY gender
ORDER BY total_revenue DESC;

#Sales by product category

SELECT
    category,
    SUM(qty) AS total_quantity_sold,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(SUM(amount), 2) AS total_revenue
FROM vrinda_sales_clean
GROUP BY category
ORDER BY total_revenue DESC;

#Top 10 best-selling products (SKU)

SELECT
    sku,
    category,
    SUM(qty) AS total_quantity_sold,
    ROUND(SUM(amount), 2) AS total_revenue
FROM vrinda_sales_clean
GROUP BY sku, category
ORDER BY total_quantity_sold DESC
LIMIT 10;

#Top 10 best-selling products (SKU)
SELECT
    sku,
    category,
    SUM(qty) AS total_quantity_sold,
    ROUND(SUM(amount), 2) AS total_revenue
FROM vrinda_sales_clean
GROUP BY sku, category
ORDER BY total_quantity_sold DESC
LIMIT 10;

#Sales by Indian state
SELECT
    ship_state,
    COUNT(DISTINCT order_id) AS total_orders,
    SUM(qty) AS total_quantity_sold,
    ROUND(SUM(amount), 2) AS total_revenue
FROM vrinda_sales_clean
GROUP BY ship_state
ORDER BY total_revenue DESC
LIMIT 10;

#Customer age-group analysis

SELECT
    CASE
        WHEN age BETWEEN 18 AND 25 THEN '18-25'
        WHEN age BETWEEN 26 AND 35 THEN '26-35'
        WHEN age BETWEEN 36 AND 45 THEN '36-45'
        WHEN age BETWEEN 46 AND 55 THEN '46-55'
        WHEN age > 55 THEN 'Above 55'
        ELSE 'Below 18'
    END AS age_group,
    COUNT(DISTINCT cust_id) AS total_customers,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(SUM(amount), 2) AS total_revenue
FROM vrinda_sales_clean
GROUP BY age_group
ORDER BY total_revenue DESC;

#Order status analysis

SELECT
    status,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(
        COUNT(DISTINCT order_id) * 100.0 /
        (SELECT COUNT(DISTINCT order_id)
         FROM vrinda_sales_clean),
        2
    ) AS percentage
FROM vrinda_sales_clean
GROUP BY status
ORDER BY total_orders DESC;

#Repeat customer analysis

SELECT
    cust_id,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(SUM(amount), 2) AS total_spent
FROM vrinda_sales_clean
GROUP BY cust_id
HAVING COUNT(DISTINCT order_id) > 1
ORDER BY total_orders DESC;

#Top 10 highest-spending customers

SELECT
    cust_id,
    gender,
    age,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(SUM(amount), 2) AS total_spent
FROM vrinda_sales_clean
GROUP BY cust_id, gender, age
ORDER BY total_spent DESC
LIMIT 10;

#Sales channel analysis

SELECT
    channel,
    COUNT(DISTINCT order_id) AS total_orders,
    SUM(qty) AS total_quantity_sold,
    ROUND(SUM(amount), 2) AS total_revenue,
    ROUND(AVG(amount), 2) AS average_sales
FROM vrinda_sales_clean
GROUP BY channel
ORDER BY total_revenue DESC;

#Sales by B2B customers

SELECT
    b2b,
    COUNT(DISTINCT order_id) AS total_orders,
    SUM(qty) AS total_quantity_sold,
    ROUND(SUM(amount), 2) AS total_revenue
FROM vrinda_sales_clean
GROUP BY b2b
ORDER BY total_revenue DESC;

#Return and refund analysis

SELECT
    status,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(SUM(amount), 2) AS total_amount
FROM vrinda_sales_clean
WHERE LOWER(TRIM(status)) IN ('returned', 'refunded')
GROUP BY status
ORDER BY total_orders DESC;

#Customer inactivity analysis (90 days)

SELECT
    cust_id,
    MAX(order_date) AS last_purchase_date,
    DATEDIFF(
        '2022-12-06',
        MAX(order_date)
    ) AS inactive_days
FROM vrinda_sales_clean
GROUP BY cust_id
HAVING DATEDIFF(
    '2022-12-06',
    MAX(order_date)
) >= 90
ORDER BY inactive_days DESC;

#Identify unique customers

SELECT
    COUNT(DISTINCT cust_id) AS unique_customers,
    COUNT(DISTINCT order_id) AS unique_orders,
    COUNT(*) AS total_records
FROM vrinda_sales_clean;

#Analyze sales by sales channel

SELECT
    channel,
    COUNT(DISTINCT order_id) AS total_orders,
    SUM(qty) AS total_quantity_sold,
    ROUND(SUM(amount), 2) AS total_revenue,
    ROUND(AVG(amount), 2) AS average_sales_per_row
FROM vrinda_sales_clean
GROUP BY channel
ORDER BY total_revenue DESC;

#Analyze B2B vs B2C sales

SELECT
    b2b,
    COUNT(DISTINCT order_id) AS total_orders,
    SUM(qty) AS total_quantity_sold,
    ROUND(SUM(amount), 2) AS total_revenue,
    ROUND(
        SUM(amount) * 100.0 /
        (SELECT SUM(amount) FROM vrinda_sales_clean),
        2
    ) AS revenue_percentage
FROM vrinda_sales_clean
GROUP BY b2b
ORDER BY total_revenue DESC;

#Analyze order status
SELECT
    status,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(
        COUNT(DISTINCT order_id) * 100.0 /
        (SELECT COUNT(DISTINCT order_id)
         FROM vrinda_sales_clean),
        2
    ) AS order_percentage,
    ROUND(SUM(amount), 2) AS total_amount
FROM vrinda_sales_clean
GROUP BY status
ORDER BY total_orders DESC;

#Analyze return and refund amounts

SELECT DISTINCT status
FROM vrinda_sales_clean
ORDER BY status;

SELECT
    status,
    COUNT(DISTINCT order_id) AS total_orders,
    SUM(qty) AS total_quantity,
    ROUND(SUM(amount), 2) AS total_amount
FROM vrinda_sales_clean
WHERE LOWER(TRIM(status)) IN ('returned', 'refunded')
GROUP BY status
ORDER BY total_amount DESC;

#Analyze sales by weekday

SELECT
    DAYNAME(order_date) AS day_of_week,
    COUNT(DISTINCT order_id) AS total_orders,
    SUM(qty) AS total_quantity_sold,
    ROUND(SUM(amount), 2) AS total_revenue
FROM vrinda_sales_clean
GROUP BY DAYOFWEEK(order_date), DAYNAME(order_date)
ORDER BY DAYOFWEEK(order_date);

#Analyze sales by quarter

SELECT
    QUARTER(order_date) AS quarter_number,
    CONCAT('Q', QUARTER(order_date)) AS quarter,
    COUNT(DISTINCT order_id) AS total_orders,
    SUM(qty) AS total_quantity_sold,
    ROUND(SUM(amount), 2) AS total_revenue
FROM vrinda_sales_clean
GROUP BY
    QUARTER(order_date),
    CONCAT('Q', QUARTER(order_date))
ORDER BY quarter_number;

#Calculate revenue contribution by category

SELECT
    category,
    ROUND(SUM(amount), 2) AS category_revenue,
    ROUND(
        SUM(amount) * 100.0 /
        (SELECT SUM(amount)
         FROM vrinda_sales_clean),
        2
    ) AS revenue_percentage
FROM vrinda_sales_clean
GROUP BY category
ORDER BY category_revenue DESC;

#Analyze average order value by sales channel

SELECT
    channel,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(
        SUM(amount) / COUNT(DISTINCT order_id),
        2
    ) AS average_order_value,
    ROUND(SUM(amount), 2) AS total_revenue
FROM vrinda_sales_clean
GROUP BY channel
ORDER BY average_order_value DESC;

#Identify the top 10 cities by revenue
SELECT
    ship_city,
    ship_state,
    COUNT(DISTINCT order_id) AS total_orders,
    SUM(qty) AS total_quantity_sold,
    ROUND(SUM(amount), 2) AS total_revenue
FROM vrinda_sales_clean
GROUP BY ship_city, ship_state
ORDER BY total_revenue DESC
LIMIT 10;

USE vrinda_store;

SELECT
    ship_city,
    ship_state,
    COUNT(DISTINCT order_id) AS total_orders,
    SUM(qty) AS total_quantity_sold,
    ROUND(SUM(amount), 2) AS total_revenue
FROM vrinda_sales_clean
GROUP BY ship_city, ship_state
ORDER BY total_revenue DESC
LIMIT 10;

#Analyze sales by product size

SELECT
    size,
    COUNT(DISTINCT order_id) AS total_orders,
    SUM(qty) AS total_quantity_sold,
    ROUND(SUM(amount), 2) AS total_revenue
FROM vrinda_sales_clean
GROUP BY size
ORDER BY total_quantity_sold DESC;

#Analyze sales by gender and age group

SELECT
    gender,
    CASE
        WHEN age BETWEEN 18 AND 25 THEN '18-25'
        WHEN age BETWEEN 26 AND 35 THEN '26-35'
        WHEN age BETWEEN 36 AND 45 THEN '36-45'
        WHEN age BETWEEN 46 AND 55 THEN '46-55'
        WHEN age > 55 THEN 'Above 55'
        ELSE 'Below 18'
    END AS age_group,
    COUNT(DISTINCT order_id) AS total_orders,
    SUM(qty) AS total_quantity_sold,
    ROUND(SUM(amount), 2) AS total_revenue
FROM vrinda_sales_clean
GROUP BY
    gender,
    CASE
        WHEN age BETWEEN 18 AND 25 THEN '18-25'
        WHEN age BETWEEN 26 AND 35 THEN '26-35'
        WHEN age BETWEEN 36 AND 45 THEN '36-45'
        WHEN age BETWEEN 46 AND 55 THEN '46-55'
        WHEN age > 55 THEN 'Above 55'
        ELSE 'Below 18'
    END
ORDER BY total_revenue DESC;

#Find the best-selling product category by gender

SELECT
    gender,
    category,
    SUM(qty) AS total_quantity_sold,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(SUM(amount), 2) AS total_revenue
FROM vrinda_sales_clean
GROUP BY gender, category
ORDER BY gender, total_revenue DESC;

#Calculate monthly revenue growth

WITH monthly_sales AS (
    SELECT
        MONTH(order_date) AS month_number,
        MONTHNAME(order_date) AS month_name,
        SUM(amount) AS monthly_revenue
    FROM vrinda_sales_clean
    GROUP BY MONTH(order_date), MONTHNAME(order_date)
),
sales_with_previous AS (
    SELECT
        month_number,
        month_name,
        monthly_revenue,
        LAG(monthly_revenue) OVER (
            ORDER BY month_number
        ) AS previous_month_revenue
    FROM monthly_sales
)
SELECT
    month_name,
    ROUND(monthly_revenue, 2) AS monthly_revenue,
    ROUND(previous_month_revenue, 2) AS previous_month_revenue,
    ROUND(
        (monthly_revenue - previous_month_revenue)
        * 100.0 / previous_month_revenue,
        2
    ) AS growth_percentage
FROM sales_with_previous
ORDER BY month_number;

#Find the top 10 customers by total spending

SELECT
    cust_id,
    gender,
    age,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(SUM(amount), 2) AS total_spent
FROM vrinda_sales_clean
GROUP BY cust_id, gender, age
ORDER BY total_spent DESC
LIMIT 10;

#Analyze sales by state

SELECT
    ship_state,
    COUNT(DISTINCT order_id) AS total_orders,
    COUNT(DISTINCT cust_id) AS unique_customer_ids,
    ROUND(SUM(amount), 2) AS total_revenue,
    ROUND(
        SUM(amount) * 100.0 /
        (SELECT SUM(amount) FROM vrinda_sales_clean),
        2
    ) AS revenue_percentage
FROM vrinda_sales_clean
GROUP BY ship_state
ORDER BY total_revenue DESC
LIMIT 10;

#Final data quality validation

SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT `index`) AS unique_records,
    SUM(order_date IS NULL) AS null_dates,
    SUM(amount IS NULL) AS null_amounts,
    SUM(qty IS NULL) AS null_quantities,
    SUM(amount < 0) AS negative_amounts,
    SUM(qty <= 0) AS invalid_quantities,
    MIN(order_date) AS first_order_date,
    MAX(order_date) AS last_order_date,
    ROUND(SUM(amount), 2) AS total_revenue
FROM vrinda_sales_clean;



-- ============================================================
-- PROJECT: E-COMMERCE SALES & CUSTOMER BEHAVIOUR ANALYSIS
-- DATASET: VRINDA STORE SALES DATA
-- DATABASE: vrinda_store
-- TOOL: MySQL 8.0
-- ============================================================


-- SECTION 1: DATABASE SETUP
CREATE DATABASE IF NOT EXISTS vrinda_store;
USE vrinda_store;


-- SECTION 2: RAW DATA EXPLORATION

SELECT *
FROM vrinda_sales_raw
LIMIT 10;

SELECT COUNT(*) AS total_records
FROM vrinda_sales_raw;

SELECT COUNT(DISTINCT `index`) AS unique_records
FROM vrinda_sales_raw;


-- SECTION 3: DATA CLEANING
-- Standardize gender values

SET SQL_SAFE_UPDATES = 0;

UPDATE vrinda_sales_raw
SET gender = CASE
    WHEN UPPER(TRIM(gender)) IN ('W', 'WOMEN') THEN 'Women'
    WHEN UPPER(TRIM(gender)) IN ('M', 'MEN') THEN 'Men'
    ELSE TRIM(gender)
END;

-- Standardize quantity values

UPDATE vrinda_sales_raw
SET qty = CASE
    WHEN LOWER(TRIM(qty)) = 'one' THEN '1'
    WHEN LOWER(TRIM(qty)) = 'two' THEN '2'
    ELSE TRIM(qty)
END;

SET SQL_SAFE_UPDATES = 1;


-- SECTION 4: CREATE CLEAN TABLE
-- Run this section only when recreating the clean table.
-- If the table already exists, drop it first only when
-- you intentionally want to rebuild it from the raw table.

CREATE TABLE IF NOT EXISTS vrinda_sales_clean AS
SELECT
    `index`,
    order_id,
    cust_id,
    TRIM(gender) AS gender,
    CAST(age AS UNSIGNED) AS age,
    STR_TO_DATE(order_date, '%d-%m-%Y') AS order_date,
    TRIM(status) AS status,
    TRIM(channel) AS channel,
    sku,
    TRIM(category) AS category,
    TRIM(size) AS size,
    CAST(qty AS UNSIGNED) AS qty,
    currency,
    CAST(amount AS DECIMAL(10,2)) AS amount,
    TRIM(ship_city) AS ship_city,
    TRIM(ship_state) AS ship_state,
    ship_postal_code,
    ship_country,
    TRIM(b2b) AS b2b
FROM vrinda_sales_raw;


-- SECTION 5: OVERALL SALES PERFORMANCE

SELECT
    SUM(amount) AS total_revenue,
    COUNT(DISTINCT order_id) AS total_orders,
    SUM(qty) AS total_quantity_sold,
    ROUND(AVG(amount), 2) AS average_sales_per_row
FROM vrinda_sales_clean;


-- SECTION 6: AVERAGE ORDER VALUE

SELECT
    ROUND(
        SUM(amount) / COUNT(DISTINCT order_id),
        2
    ) AS average_order_value
FROM vrinda_sales_clean;


-- SECTION 7: MONTHLY SALES ANALYSIS

SELECT
    MONTH(order_date) AS month_number,
    MONTHNAME(order_date) AS month_name,
    ROUND(SUM(amount), 2) AS monthly_revenue,
    COUNT(DISTINCT order_id) AS total_orders
FROM vrinda_sales_clean
GROUP BY MONTH(order_date), MONTHNAME(order_date)
ORDER BY month_number;


-- SECTION 8: GENDER-WISE SALES ANALYSIS

SELECT
    gender,
    COUNT(DISTINCT order_id) AS total_orders,
    SUM(qty) AS total_quantity,
    ROUND(SUM(amount), 2) AS total_revenue,
    ROUND(
        SUM(amount) * 100.0 /
        (SELECT SUM(amount) FROM vrinda_sales_clean),
        2
    ) AS revenue_percentage
FROM vrinda_sales_clean
GROUP BY gender
ORDER BY total_revenue DESC;


-- SECTION 9: CATEGORY-WISE SALES ANALYSIS

SELECT
    category,
    SUM(qty) AS total_quantity_sold,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(SUM(amount), 2) AS total_revenue
FROM vrinda_sales_clean
GROUP BY category
ORDER BY total_revenue DESC;


-- SECTION 10: TOP 10 PRODUCTS BY QUANTITY

SELECT
    sku,
    category,
    SUM(qty) AS total_quantity_sold,
    ROUND(SUM(amount), 2) AS total_revenue
FROM vrinda_sales_clean
GROUP BY sku, category
ORDER BY total_quantity_sold DESC
LIMIT 10;


-- SECTION 11: STATE-WISE SALES ANALYSIS

SELECT
    ship_state,
    COUNT(DISTINCT order_id) AS total_orders,
    SUM(qty) AS total_quantity_sold,
    ROUND(SUM(amount), 2) AS total_revenue
FROM vrinda_sales_clean
GROUP BY ship_state
ORDER BY total_revenue DESC
LIMIT 10;


-- SECTION 12: AGE-GROUP ANALYSIS

SELECT
    CASE
        WHEN age BETWEEN 18 AND 25 THEN '18-25'
        WHEN age BETWEEN 26 AND 35 THEN '26-35'
        WHEN age BETWEEN 36 AND 45 THEN '36-45'
        WHEN age BETWEEN 46 AND 55 THEN '46-55'
        WHEN age > 55 THEN 'Above 55'
        ELSE 'Below 18'
    END AS age_group,
    COUNT(DISTINCT cust_id) AS total_customers,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(SUM(amount), 2) AS total_revenue
FROM vrinda_sales_clean
GROUP BY age_group
ORDER BY total_revenue DESC;


-- SECTION 13: ORDER STATUS ANALYSIS

SELECT
    status,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(
        COUNT(DISTINCT order_id) * 100.0 /
        (SELECT COUNT(DISTINCT order_id)
         FROM vrinda_sales_clean),
        2
    ) AS order_percentage
FROM vrinda_sales_clean
GROUP BY status
ORDER BY total_orders DESC;


-- SECTION 14: REPEAT CUSTOMER ANALYSIS
-- Interpret only after verifying customer IDs are persistent.

SELECT
    cust_id,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(SUM(amount), 2) AS total_spent
FROM vrinda_sales_clean
GROUP BY cust_id
HAVING COUNT(DISTINCT order_id) > 1
ORDER BY total_orders DESC;


-- SECTION 15: TOP 10 CUSTOMERS BY SPENDING

SELECT
    cust_id,
    gender,
    age,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(SUM(amount), 2) AS total_spent
FROM vrinda_sales_clean
GROUP BY cust_id, gender, age
ORDER BY total_spent DESC
LIMIT 10;


-- SECTION 16: SALES CHANNEL ANALYSIS

SELECT
    channel,
    COUNT(DISTINCT order_id) AS total_orders,
    SUM(qty) AS total_quantity_sold,
    ROUND(SUM(amount), 2) AS total_revenue,
    ROUND(AVG(amount), 2) AS average_sales_per_row
FROM vrinda_sales_clean
GROUP BY channel
ORDER BY total_revenue DESC;


-- SECTION 17: B2B VS B2C ANALYSIS

SELECT
    b2b,
    COUNT(DISTINCT order_id) AS total_orders,
    SUM(qty) AS total_quantity_sold,
    ROUND(SUM(amount), 2) AS total_revenue
FROM vrinda_sales_clean
GROUP BY b2b
ORDER BY total_revenue DESC;


-- SECTION 18: RETURN AND REFUND ANALYSIS

SELECT
    status,
    COUNT(DISTINCT order_id) AS total_orders,
    SUM(qty) AS total_quantity,
    ROUND(SUM(amount), 2) AS total_amount
FROM vrinda_sales_clean
WHERE LOWER(TRIM(status)) IN ('returned', 'refunded')
GROUP BY status;


-- SECTION 19: WEEKDAY SALES ANALYSIS

SELECT
    DAYNAME(order_date) AS day_of_week,
    COUNT(DISTINCT order_id) AS total_orders,
    SUM(qty) AS total_quantity_sold,
    ROUND(SUM(amount), 2) AS total_revenue
FROM vrinda_sales_clean
GROUP BY DAYOFWEEK(order_date), DAYNAME(order_date)
ORDER BY DAYOFWEEK(order_date);


-- SECTION 20: QUARTERLY SALES ANALYSIS

SELECT
    QUARTER(order_date) AS quarter_number,
    CONCAT('Q', QUARTER(order_date)) AS quarter,
    COUNT(DISTINCT order_id) AS total_orders,
    SUM(qty) AS total_quantity_sold,
    ROUND(SUM(amount), 2) AS total_revenue
FROM vrinda_sales_clean
GROUP BY
    QUARTER(order_date),
    CONCAT('Q', QUARTER(order_date))
ORDER BY quarter_number;


-- SECTION 21: CATEGORY REVENUE CONTRIBUTION

SELECT
    category,
    ROUND(SUM(amount), 2) AS category_revenue,
    ROUND(
        SUM(amount) * 100.0 /
        (SELECT SUM(amount) FROM vrinda_sales_clean),
        2
    ) AS revenue_percentage
FROM vrinda_sales_clean
GROUP BY category
ORDER BY category_revenue DESC;


-- SECTION 22: AOV BY SALES CHANNEL

SELECT
    channel,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(
        SUM(amount) / COUNT(DISTINCT order_id),
        2
    ) AS average_order_value,
    ROUND(SUM(amount), 2) AS total_revenue
FROM vrinda_sales_clean
GROUP BY channel
ORDER BY average_order_value DESC;


-- SECTION 23: CITY-WISE SALES ANALYSIS

SELECT
    ship_city,
    ship_state,
    COUNT(DISTINCT order_id) AS total_orders,
    SUM(qty) AS total_quantity_sold,
    ROUND(SUM(amount), 2) AS total_revenue
FROM vrinda_sales_clean
GROUP BY ship_city, ship_state
ORDER BY total_revenue DESC
LIMIT 10;


-- SECTION 24: PRODUCT SIZE ANALYSIS

SELECT
    size,
    COUNT(DISTINCT order_id) AS total_orders,
    SUM(qty) AS total_quantity_sold,
    ROUND(SUM(amount), 2) AS total_revenue
FROM vrinda_sales_clean
GROUP BY size
ORDER BY total_quantity_sold DESC;


-- SECTION 25: GENDER AND AGE-GROUP ANALYSIS

SELECT
    gender,
    CASE
        WHEN age BETWEEN 18 AND 25 THEN '18-25'
        WHEN age BETWEEN 26 AND 35 THEN '26-35'
        WHEN age BETWEEN 36 AND 45 THEN '36-45'
        WHEN age BETWEEN 46 AND 55 THEN '46-55'
        WHEN age > 55 THEN 'Above 55'
        ELSE 'Below 18'
    END AS age_group,
    COUNT(DISTINCT order_id) AS total_orders,
    SUM(qty) AS total_quantity_sold,
    ROUND(SUM(amount), 2) AS total_revenue
FROM vrinda_sales_clean
GROUP BY
    gender,
    CASE
        WHEN age BETWEEN 18 AND 25 THEN '18-25'
        WHEN age BETWEEN 26 AND 35 THEN '26-35'
        WHEN age BETWEEN 36 AND 45 THEN '36-45'
        WHEN age BETWEEN 46 AND 55 THEN '46-55'
        WHEN age > 55 THEN 'Above 55'
        ELSE 'Below 18'
    END
ORDER BY total_revenue DESC;


-- SECTION 26: CATEGORY PREFERENCE BY GENDER

SELECT
    gender,
    category,
    SUM(qty) AS total_quantity_sold,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(SUM(amount), 2) AS total_revenue
FROM vrinda_sales_clean
GROUP BY gender, category
ORDER BY gender, total_revenue DESC;


-- SECTION 27: MONTH-OVER-MONTH REVENUE GROWTH

WITH monthly_sales AS (
    SELECT
        MONTH(order_date) AS month_number,
        MONTHNAME(order_date) AS month_name,
        SUM(amount) AS monthly_revenue
    FROM vrinda_sales_clean
    GROUP BY MONTH(order_date), MONTHNAME(order_date)
),
sales_with_previous AS (
    SELECT
        month_number,
        month_name,
        monthly_revenue,
        LAG(monthly_revenue) OVER (
            ORDER BY month_number
        ) AS previous_month_revenue
    FROM monthly_sales
)
SELECT
    month_name,
    ROUND(monthly_revenue, 2) AS monthly_revenue,
    ROUND(previous_month_revenue, 2) AS previous_month_revenue,
    ROUND(
        (monthly_revenue - previous_month_revenue)
        * 100.0 / previous_month_revenue,
        2
    ) AS growth_percentage
FROM sales_with_previous
ORDER BY month_number;


-- SECTION 28: FINAL DATA QUALITY VALIDATION

SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT `index`) AS unique_records,
    SUM(order_date IS NULL) AS null_dates,
    SUM(amount IS NULL) AS null_amounts,
    SUM(qty IS NULL) AS null_quantities,
    SUM(amount < 0) AS negative_amounts,
    SUM(qty <= 0) AS invalid_quantities,
    MIN(order_date) AS first_order_date,
    MAX(order_date) AS last_order_date,
    ROUND(SUM(amount), 2) AS total_revenue
FROM vrinda_sales_clean;


-- END OF PROJECT
-- ============================================================











