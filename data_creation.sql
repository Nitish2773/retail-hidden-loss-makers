-- ============================================================
-- RETAIL HIDDEN LOSS MAKERS
-- Database Setup & Data Preparation
-- Tool: SQL Server (T-SQL)
-- ============================================================


-- ============================================================
-- STEP 1: CREATE DATABASE
-- Create a dedicated database for the project
-- ============================================================

CREATE DATABASE retail_hidden_loss_makers;
GO

USE retail_hidden_loss_makers;
GO


-- ============================================================
-- STEP 2: CREATE TABLES
-- Designing a normalized retail schema
-- Tables:
--   customers      -> customer information
--   products       -> product catalog
--   transactions   -> order line items
--   returns        -> returned products
-- ============================================================


-- ------------------------------------------------------------
-- Customers Table
-- Stores unique customer information
-- ------------------------------------------------------------
CREATE TABLE customers (
    customer_id VARCHAR(20) PRIMARY KEY,
    customer_name VARCHAR(100),
    segment VARCHAR(50),
    region VARCHAR(50)
);


-- ------------------------------------------------------------
-- Products Table
-- Stores unique product catalog details
-- ------------------------------------------------------------
CREATE TABLE products (
    product_id VARCHAR(20) PRIMARY KEY,
    product_name VARCHAR(200),
    category VARCHAR(50),
    sub_category VARCHAR(50),
    discount_pct DECIMAL(5,2),
    cost_price DECIMAL(10,2)
);


-- ------------------------------------------------------------
-- Transactions Table
-- Each row represents a product sold in an order
-- ------------------------------------------------------------
CREATE TABLE transactions (
    order_id VARCHAR(20),
    product_id VARCHAR(20),
    customer_id VARCHAR(20),
    order_date DATE,
    quantity INT,
    selling_price DECIMAL(10,2),

    -- Foreign keys enforce relational integrity
    FOREIGN KEY (product_id) REFERENCES products(product_id),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);


-- ------------------------------------------------------------
-- Returns Table
-- Tracks returned products
-- ------------------------------------------------------------
CREATE TABLE returns (
    return_id INT IDENTITY(1,1) PRIMARY KEY,
    order_id VARCHAR(20),
    product_id VARCHAR(20),
    return_qty INT,
    return_date DATE
);



-- ============================================================
-- STEP 3: LOAD CUSTOMERS TABLE
-- Extract unique customers from the raw Superstore dataset
-- GROUP BY ensures one row per customer
-- ============================================================

INSERT INTO customers
SELECT
    [Customer_ID],
    MAX([Customer_Name]) AS customer_name,
    MAX(Segment) AS segment,
    MAX(Region) AS region
FROM Superstore
GROUP BY [Customer_ID];

-- Verify customer data
SELECT * FROM customers;



-- ============================================================
-- STEP 4: LOAD PRODUCTS TABLE
-- Extract unique product catalog
-- Calculate cost_price from Sales and Profit
-- ============================================================

INSERT INTO products
SELECT
    [Product_ID],
    MAX([Product_Name]) AS product_name,
    MAX(Category) AS category,
    MAX([Sub_Category]) AS sub_category,
    AVG(Discount) * 100 AS discount_pct,
    AVG((Sales - Profit) / NULLIF(Quantity,0)) AS cost_price
FROM Superstore
GROUP BY [Product_ID];

-- Verify product data
SELECT * FROM products;



-- ============================================================
-- STEP 5: LOAD TRANSACTIONS TABLE
-- Each row represents a sale of a product in an order
-- selling_price calculated as Sales / Quantity
-- ============================================================

INSERT INTO transactions
SELECT
    [Order_ID],
    [Product_ID],
    [Customer_ID],
    [Order_Date],
    Quantity,
    Sales / NULLIF(Quantity,0) AS selling_price
FROM Superstore;

-- Verify transactions
SELECT * FROM transactions;



-- ============================================================
-- STEP 6: GENERATE SAMPLE RETURNS DATA
-- The original Superstore dataset does not include
-- product-level return quantities.
-- For demonstration, we randomly simulate 100 returns.
-- ============================================================



INSERT INTO returns (order_id, product_id, return_qty, return_date)
SELECT
    order_id,
    product_id,
    1 + ABS(CHECKSUM(NEWID())) % 2,
    DATEADD(day,7,order_date)
FROM transactions
WHERE ABS(CHECKSUM(NEWID())) % 100 < 5;

-- Verify return records
SELECT * FROM returns;

-- ============================================================
-- END OF DATA PREPARATION
-- ============================================================

