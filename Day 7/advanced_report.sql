-- DAY 7: RETAIL RETURNS AND REFUNDS
-- Create a fresh database
CREATE DATABASE day7_retail;

-- Select the database
USE day7_retail;

-- 1. Customers Table
CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    customer_name VARCHAR(100),
    city VARCHAR(50)
);

-- 2. Products Table
CREATE TABLE products (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(100),
    category VARCHAR(50),
    price DECIMAL(10, 2)
);

-- 3. Stores Table
CREATE TABLE stores (
    store_id INT PRIMARY KEY,
    store_name VARCHAR(100),
    region VARCHAR(50)
);

-- 4. Orders Table
CREATE TABLE orders (
    order_id INT PRIMARY KEY,
    customer_id INT,
    store_id INT,
    order_date DATE,
    FOREIGN KEY (customer_id) REFERENCES customers (customer_id),
    FOREIGN KEY (store_id) REFERENCES stores (store_id)
);

-- 5. Order Items Table
CREATE TABLE order_items (
    item_id INT PRIMARY KEY,
    order_id INT,
    product_id INT,
    quantity INT,
    unit_price DECIMAL(10, 2),
    FOREIGN KEY (order_id) REFERENCES orders (order_id),
    FOREIGN KEY (product_id) REFERENCES products (product_id)
);

-- 6. Returns Table
CREATE TABLE returns (
    return_id INT PRIMARY KEY,
    item_id INT,
    return_quantity INT,
    return_date DATE,
    FOREIGN KEY (item_id) REFERENCES order_items (item_id)
);

-- 7. Refunds Table
CREATE TABLE refunds (
    refund_id INT PRIMARY KEY,
    return_id INT,
    refund_amount DECIMAL(10, 2),
    refund_date DATE,
    FOREIGN KEY (return_id) REFERENCES returns (return_id)
);

-- 8. Employees Table
CREATE TABLE employees (
    employee_id INT PRIMARY KEY,
    employee_name VARCHAR(100),
    manager_id INT,
    FOREIGN KEY (manager_id) REFERENCES employees (employee_id)
);

SHOW TABLES;

-- Insert Customers
INSERT INTO
    customers
VALUES
    (1, 'Arun', 'Chennai'),
    (2, 'Priya', 'Bangalore'),
    (3, 'Rahul', 'Hyderabad'),
    (4, 'Divya', 'Chennai'),
    (5, 'Kumar', 'Bangalore');

-- Insert Products
INSERT INTO
    products
VALUES
    (101, 'Laptop', 'Electronics', 50000),
    (102, 'Mobile', 'Electronics', 20000),
    (103, 'Headphones', 'Accessories', 2000),
    (104, 'Keyboard', 'Accessories', 1500),
    (105, 'Monitor', 'Electronics', 12000);

-- Insert Stores
INSERT INTO
    stores
VALUES
    (1, 'Chennai Store', 'South'),
    (2, 'Bangalore Store', 'South'),
    (3, 'Hyderabad Store', 'South');

-- Insert Orders
INSERT INTO
    orders
VALUES
    (1, 1, 1, '2026-01-10'),
    (2, 2, 2, '2026-01-15'),
    (3, 3, 3, '2026-02-05'),
    (4, 4, 1, '2026-02-10'),
    (5, 5, 2, '2026-03-01');

-- Insert Order Items
INSERT INTO
    order_items
VALUES
    (1, 1, 101, 10, 50000),
    (2, 1, 102, 20, 20000),
    (3, 2, 103, 100, 2000),
    (4, 2, 104, 50, 1500),
    (5, 3, 105, 40, 12000),
    (6, 3, 101, 20, 50000),
    (7, 4, 102, 30, 20000),
    (8, 4, 103, 80, 2000),
    (9, 5, 104, 100, 1500),
    (10, 5, 105, 20, 12000);

-- Insert Returns
INSERT INTO
    returns
VALUES
    (1, 1, 2, '2026-01-20'),
    (2, 2, 1, '2026-01-22'),
    (3, 3, 20, '2026-01-25'),
    (4, 4, 2, '2026-01-28'),
    (5, 5, 5, '2026-02-10'),
    (6, 6, 1, '2026-02-15'),
    (7, 7, 10, '2026-02-20'),
    (8, 8, 5, '2026-02-25');

-- Insert Refunds
INSERT INTO
    refunds
VALUES
    (1, 1, 100000, '2026-01-21'),
    (2, 2, 20000, '2026-01-23'),
    (3, 3, 40000, '2026-01-26'),
    (4, 5, 60000, '2026-02-11'),
    (5, 7, 200000, '2026-02-21');

-- Insert Employees
INSERT INTO
    employees
VALUES
    (1, 'Ramesh', NULL),
    (2, 'Suresh', 1),
    (3, 'Mahesh', 1),
    (4, 'Karthik', 2),
    (5, 'Vijay', 2);

-- Q1: Products with Return Rate Above 10%
SELECT
    p.product_id,
    p.product_name,
    SUM(oi.quantity) AS total_sold,
    SUM(COALESCE(r.return_quantity, 0)) AS total_returned,
    ROUND(
        SUM(COALESCE(r.return_quantity, 0)) * 100.0 / SUM(oi.quantity),
        2
    ) AS return_rate
FROM
    products p
    JOIN order_items oi ON p.product_id = oi.product_id
    LEFT JOIN returns r ON oi.item_id = r.item_id
GROUP BY
    p.product_id,
    p.product_name
HAVING
    return_rate > 10;

-- Q2: Customers with Returns but No Refund
SELECT
    c.customer_id,
    c.customer_name,
    r.return_id,
    r.return_date,
    r.return_quantity
FROM
    customers c
    JOIN orders o ON c.customer_id = o.customer_id
    JOIN order_items oi ON o.order_id = oi.order_id
    JOIN returns r ON oi.item_id = r.item_id
    LEFT JOIN refunds rf ON r.return_id = rf.return_id
WHERE
    rf.refund_id IS NULL;

-- Q3: Store with the Highest Refund Value
SELECT
    s.store_id,
    s.store_name,
    SUM(rf.refund_amount) AS total_refund
FROM
    stores s
    JOIN orders o ON s.store_id = o.store_id
    JOIN order_items oi ON o.order_id = oi.order_id
    JOIN returns r ON oi.item_id = r.item_id
    JOIN refunds rf ON r.return_id = rf.return_id
GROUP BY
    s.store_id,
    s.store_name
ORDER BY
    total_refund DESC
LIMIT
    1;

-- Q4: Employees and Their Managers
SELECT
    e.employee_id,
    e.employee_name AS employee_name,
    m.employee_name AS manager_name
FROM
    employees e
    LEFT JOIN employees m ON e.manager_id = m.employee_id;

-- Q5: Products with the Highest Number of Returns
SELECT
    p.product_id,
    p.product_name,
    SUM(r.return_quantity) AS total_returned
FROM
    products p
    JOIN order_items oi ON p.product_id = oi.product_id
    JOIN returns r ON oi.item_id = r.item_id
GROUP BY
    p.product_id,
    p.product_name
ORDER BY
    total_returned DESC
LIMIT
    1;