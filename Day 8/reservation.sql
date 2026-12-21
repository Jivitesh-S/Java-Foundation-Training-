-- DAY 8: RETAIL INVENTORY RESERVATION
CREATE DATABASE day8_retail;

USE day8_retail;

-- 1. Products Table
CREATE TABLE products (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(100),
    category VARCHAR(50),
    stock INT,
    price DECIMAL(10, 2)
);

-- 2. Orders Table
CREATE TABLE orders (
    order_id INT PRIMARY KEY,
    customer_name VARCHAR(100),
    order_date DATE,
    total_amount DECIMAL(10, 2)
);

-- 3. Order Items Table
CREATE TABLE order_items (
    item_id INT PRIMARY KEY,
    order_id INT,
    product_id INT,
    quantity INT,
    price DECIMAL(10, 2),
    FOREIGN KEY (order_id) REFERENCES orders (order_id),
    FOREIGN KEY (product_id) REFERENCES products (product_id)
);

INSERT INTO
    products
VALUES
    (1, 'Laptop', 'Electronics', 20, 50000),
    (2, 'Mobile', 'Electronics', 50, 20000),
    (3, 'Headphones', 'Accessories', 100, 2000),
    (4, 'Keyboard', 'Accessories', 80, 1500),
    (5, 'Monitor', 'Electronics', 15, 12000);

SELECT
    *
FROM
    products;

-- TASK 1: SUCCESSFUL STOCK RESERVATION
START TRANSACTION;

-- Check available stock
SELECT
    product_id,
    product_name,
    stock
FROM
    products
WHERE
    product_id = 1 FOR
UPDATE;

-- Check whether sufficient stock is available
UPDATE products
SET
    stock = stock - 2
WHERE
    product_id = 1
    AND stock >= 2;

-- Create order
INSERT INTO
    orders
VALUES
    (101, 'Arun', CURDATE(), 100000);

-- Insert order item
INSERT INTO
    order_items
VALUES
    (1, 101, 1, 2, 50000);

-- Complete transaction
COMMIT;

-- Verify results
SELECT
    *
FROM
    products
WHERE
    product_id = 1;

SELECT
    *
FROM
    orders
WHERE
    order_id = 101;

SELECT
    *
FROM
    order_items
WHERE
    order_id = 101;

-- TASK 1: ROLLBACK DEMONSTRATION
START TRANSACTION;

-- Check available stock
SELECT
    stock
FROM
    products
WHERE
    product_id = 5 FOR
UPDATE;

-- Attempt to reserve more stock than available
UPDATE products
SET
    stock = stock - 100
WHERE
    product_id = 5
    AND stock >= 100;

-- Check whether stock was sufficient
SELECT
    ROW_COUNT() AS rows_updated;

ROLLBACK;

SELECT
    *
FROM
    products
WHERE
    product_id = 5;

SELECT
    *
FROM
    orders;