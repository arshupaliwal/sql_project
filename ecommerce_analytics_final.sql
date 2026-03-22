/*
==========================================================================
PROJECT: ECOMMERCE ANALYTICS MASTER SCHEMA
AUTHOR: Aabhas Paliwal
DATE: 2026-03-22
DESCRIPTION: End-to-end SQL project including Database Setup, 
             Table Schemas, ETL logic, and Business Intelligence Views.
==========================================================================
*/

CREATE DATABASE ECOMMERCE_ANALYTICS;
GO
USE ECOMMERCE_ANALYTICS;
GO

CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    customer_name VARCHAR(100),
    gender VARCHAR(10),
    age INT,
    city VARCHAR(50),
    state VARCHAR(50),
    signup_date DATE,
    customer_segment VARCHAR(20)
);

CREATE TABLE products (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(100),
    category VARCHAR(50),
    price DECIMAL(10,2)
);

CREATE TABLE orders (
    order_id INT PRIMARY KEY,
    order_date DATE,
    customer_id INT,
    product_id INT,
    region VARCHAR(100),
    channel VARCHAR(100),
    quantity INT,
    unit_price DECIMAL(10,2),
    discount DECIMAL(10,2),
    revenue DECIMAL(10,2),
    shipping_cost DECIMAL(10,2),
    delivery_days INT,
    return_flag INT
);

IF OBJECT_ID('OrderDataset', 'U') IS NOT NULL
    DROP TABLE OrderDataset;

CREATE TABLE OrderDataset (
    order_id INT PRIMARY KEY,
    order_date DATE,
    customer_id INT,
    product_id INT,
    region VARCHAR(100),
    channel VARCHAR(100),
    quantity INT,
    unit_price DECIMAL(10,2),
    discount DECIMAL(10,2),
    revenue DECIMAL(10,2),
    shipping_cost DECIMAL(10,2),
    delivery_days INT,
    return_flag INT
);

INSERT INTO OrderDataset (
    order_id, order_date, customer_id, product_id, region, 
    channel, quantity, unit_price, discount, revenue, 
    shipping_cost, delivery_days, return_flag
)
SELECT 
    order_id, 
    order_date, 
    customer_id, 
    product_id, 
    region, 
    channel, 
    quantity,
    unit_price, 
    discount, 
    revenue, 
    shipping_cost, 
    delivery_days, 
    return_flag
FROM orders;

IF OBJECT_ID('date_table', 'U') IS NOT NULL
    DROP TABLE date_table;

CREATE TABLE date_table (
    full_date DATE PRIMARY KEY,
    year INT,
    quarter INT,
    month INT,
    month_name VARCHAR(20),
    day INT,
    day_name VARCHAR(20),
    week_number INT
);

DECLARE @StartDate DATE = '2020-01-01';
DECLARE @EndDate DATE = '2025-12-31';

WHILE @StartDate <= @EndDate
BEGIN
    INSERT INTO date_table
    VALUES (
        @StartDate, 
        YEAR(@StartDate), 
        DATEPART(QUARTER,@StartDate), 
        MONTH(@StartDate), 
        DATENAME(MONTH,@StartDate), 
        DAY(@StartDate), 
        DATENAME(WEEKDAY,@StartDate), 
        DATEPART(WEEK,@StartDate)
    );
    SET @StartDate = DATEADD(DAY,1,@StartDate);
END;
GO

CREATE VIEW CHANNEL_ANALYSIS AS
SELECT channel, SUM(revenue) AS total_revenue
FROM OrderDataset 
GROUP BY channel;
GO

CREATE VIEW CUSTOMER_ANALYSIS AS 
SELECT 
    c.customer_id, 
    c.customer_name, 
    COUNT(o.order_id) AS total_orders, 
    SUM(o.revenue) AS lifetime_value
FROM OrderDataset o 
JOIN customers c ON o.customer_id = c.customer_id
GROUP BY c.customer_id, c.customer_name;
GO

CREATE VIEW DELIVERY_ANALYSIS AS 
SELECT region, AVG(delivery_days) AS avg_delivery_time
FROM OrderDataset 
GROUP BY region;
GO

CREATE VIEW GROUPBY_YEAR_MONTH_ANALYSIS AS 
SELECT 
    YEAR(order_date) AS order_year, 
    MONTH(order_date) AS order_month, 
    SUM(revenue) AS total_revenue
FROM OrderDataset 
GROUP BY YEAR(order_date), MONTH(order_date);
GO

CREATE VIEW PRODUCT_NAME_ANALYSIS AS 
SELECT TOP 10 
    p.product_name, 
    SUM(o.quantity) AS total_units_sold, 
    SUM(o.revenue) AS total_revenue
FROM OrderDataset o 
JOIN products p ON o.product_id = p.product_id
GROUP BY p.product_name 
ORDER BY total_units_sold DESC;
GO

CREATE VIEW RETURN_ANALYSIS AS 
SELECT 
    p.product_name, 
    COUNT(CASE WHEN o.return_flag = 1 THEN 1 END) AS total_returns, 
    COUNT(o.order_id) AS total_orders,
    ROUND(
        COUNT(CASE WHEN o.return_flag = 1 THEN 1 END) * 100.0 
        / COUNT(o.order_id), 2
    ) AS return_rate_percentage
FROM OrderDataset o 
JOIN products p ON o.product_id = p.product_id
GROUP BY p.product_name;
GO

CREATE VIEW RUNNING_TOTAL_ANALYSIS AS 
SELECT 
    order_date, 
    SUM(revenue) AS daily_revenue, 
    SUM(SUM(revenue)) OVER (ORDER BY order_date) AS running_total
FROM OrderDataset 
GROUP BY order_date;
GO

CREATE VIEW YEAR_MONTHLY_ANALYSIS AS 
SELECT 
    YEAR(order_date) AS year, 
    MONTH(order_date) AS month, 
    SUM(revenue) AS monthly_revenue
FROM OrderDataset 
GROUP BY YEAR(order_date), MONTH(order_date);
GO

SELECT 
    order_id, 
    revenue, 
    shipping_cost, 
    ROUND(revenue - shipping_cost, 2) AS profit
FROM OrderDataset;

SELECT 
    customer_id, 
    SUM(revenue) AS total_revenue, 
    RANK() OVER (ORDER BY SUM(revenue) DESC) AS revenue_rank
FROM OrderDataset 
GROUP BY customer_id;
