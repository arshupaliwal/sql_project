/*
==========================================================================
PROJECT: ECOMMERCE ANALYTICS MASTER SCHEMA
AUTHOR: Aabhas Paliwal
DATE: 2026-03-22
DESCRIPTION: Comprehensive SQL architecture including Database Setup, 
             Table Schemas, ETL logic, and Business Intelligence Views.
==========================================================================
*/

-- 1. DATABASE INITIALIZATION
CREATE DATABASE ECOMMERCE_ANALYTICS;
GO
USE ECOMMERCE_ANALYTICS;
GO

-- 2. CORE TABLE SCHEMAS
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

-- 3. ETL & DATA TRANSFORMATION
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
    qunatity,
    unit_price, 
    (CAST(DATEPART(HOUR, discount) AS DECIMAL(10,2)) * 60) + DATEPART(MINUTE, discount), 
    revenue, 
    shipping_cost, 
    delivery_days, 
    return_flag
FROM orders;

-- 4. CALENDAR DIMENSION TABLE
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
    VALUES (@StartDate, YEAR(@StartDate), DATEPART(QUARTER,@StartDate), MONTH(@StartDate), 
            DATENAME(MONTH,@StartDate), DAY(@StartDate), DATENAME(WEEKDAY,@StartDate), DATEPART(WEEK,@StartDate))
    SET @StartDate = DATEADD(DAY,1,@StartDate)
END;
GO
