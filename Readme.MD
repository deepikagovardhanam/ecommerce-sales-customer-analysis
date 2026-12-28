# Project 1: E-Commerce Sales & Customer Behaviour Analysis

## 1. Project Overview

This project focuses on analyzing e-commerce sales data using **MySQL 8.0**.

The objective is to explore sales performance, customer purchasing patterns, product category performance, and geographical sales distribution using SQL queries.

The analysis uses the Vrinda Store Sales Dataset, containing 31,047 records from 2022.

The project involves data cleaning, data validation, exploratory data analysis (EDA), and business insight generation.

## 2. Tools and Technologies

- **Database:** MySQL 8.0
- **SQL Environment:** MySQL Workbench
- **Dataset:** Vrinda Store Sales Dataset (CSV)
- **Key SQL Concepts:** SELECT, WHERE, GROUP BY, ORDER BY, aggregate functions, subqueries, CASE statements, CTEs, and window functions.

## 3. Project Objectives

1. Analyze overall sales and revenue performance.
2. Identify the best-performing product categories.
3. Understand customer demographics and purchasing patterns.
4. Analyze sales across months, quarters, and weekdays.
5. Identify high-performing sales channels and geographical markets.
6. Generate meaningful business insights from sales data.


## 4. Dataset Details

- **Dataset:** Vrinda Store Sales Dataset
- **Total Records:** 31,047
- **Time Period:** 2022
- **Currency:** Indian Rupees (INR)
- **Raw Table:** `vrinda_sales_raw`
- **Clean Table:** `vrinda_sales_clean`

The dataset includes order details, customer demographics, product information, sales amounts, order status, sales channels, and shipping locations.

## 5. Data Cleaning and Preparation

The following data-cleaning steps were performed using SQL:

1. Checked duplicate records.
2. Checked missing values in important columns.
3. Standardized gender values.
4. Cleaned quantity values stored as text.
5. Converted order dates into the DATE format.
6. Converted age and quantity into numeric data types.
7. Converted sales amounts into DECIMAL format.
8. Created the cleaned table `vrinda_sales_clean`.
9. Validated the cleaned data.

## 6. SQL Analysis Performed

The following analyses were performed using MySQL:

1. Overall sales and revenue analysis.
2. Monthly and quarterly sales trends.
3. Gender-wise sales analysis.
4. Product category performance.
5. Top-selling products (SKU).
6. State-wise and city-wise sales analysis.
7. Age-group analysis.
8. Order status analysis.
9. Repeat customer analysis.
10. Sales channel performance.
11. B2B sales analysis.
12. Product size analysis.
13. Weekday sales analysis.
14. Month-over-month revenue growth.
15. Customer spending analysis.

All SQL queries are documented in `SQL/vrinda_sales_analysis.sql`.

## 7. Key Findings

- **Total Revenue:** ₹21,176,377
- **Total Orders:** 28,471
- **Total Quantity Sold:** 31,237
- **Total Records Analyzed:** 31,047

### Monthly Sales
- March recorded the highest monthly revenue.
- November recorded the lowest monthly revenue.

### Product Category Performance
- Set was the highest revenue-generating category.
- Kurta was the second-highest revenue-generating category.

### Data Quality
- No duplicate index values were found.
- No missing dates, amounts, or quantities were found in the cleaned dataset.
- No negative sales amounts were found.

## 8. Business Insights

1. The Set category contributes the largest share of total revenue.
2. March was the strongest month in terms of revenue.
3. November recorded the lowest monthly revenue.
4. Sales performance varies across product categories and geographical locations.
5. Analyzing customer demographics and sales channels can help businesses understand purchasing patterns.

## 9. Conclusion

This project demonstrates how SQL can be used to clean, validate, and analyze e-commerce sales data.

Using MySQL 8.0, the analysis explores revenue trends, product performance, customer demographics, and geographical sales distribution.

The findings can help businesses understand sales performance and identify areas for improvement.

## 10. Project Structure

```text
Ecommerce-Sales-Customer-Analysis/
│
├── Dataset/
│   └── Uncleaned Vrinda Store Sales Data.csv
│
├── SQL/
│   └── vrinda_sales_analysis.sql
│
├── Dashboard/
│
└── README.md
```