CREATE DATABASE day6_retail;

USE day6_retail;

CREATE DATABASE IF NOT EXISTS day6_retail;

USE day6_retail;

-- 1. Customers Table
CREATE TABLE customers (
    customer_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_name VARCHAR(100) NOT NULL,
    city VARCHAR(100)
);

-- 2. Products Table
CREATE TABLE products (
    product_id INT PRIMARY KEY AUTO_INCREMENT,
    product_name VARCHAR(100) NOT NULL,
    category VARCHAR(100),
    price DECIMAL(10, 2)
);

-- 3. Orders Table
CREATE TABLE orders (
    order_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT,
    order_date DATE,
    FOREIGN KEY (customer_id) REFERENCES customers (customer_id)
);

-- 4. Order Items Table
CREATE TABLE order_items (
    item_id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT,
    product_id INT,
    quantity INT,
    unit_price DECIMAL(10, 2),
    FOREIGN KEY (order_id) REFERENCES orders (order_id),
    FOREIGN KEY (product_id) REFERENCES products (product_id)
);

-- 5. Payments Table
CREATE TABLE payments (
    payment_id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT,
    payment_date DATE,
    payment_amount DECIMAL(10, 2),
    FOREIGN KEY (order_id) REFERENCES orders (order_id)
);

INSERT INTO
    customers (customer_name, city)
VALUES
    ('Arun', 'Chennai'),
    ('Kumar', 'Bangalore'),
    ('Priya', 'Chennai'),
    ('Divya', 'Hyderabad'),
    ('Rahul', 'Bangalore'),
    ('Sneha', 'Chennai');

INSERT INTO
    products (product_name, category, price)
VALUES
    ('Laptop', 'Electronics', 50000),
    ('Mobile', 'Electronics', 20000),
    ('Headphones', 'Accessories', 2000),
    ('Keyboard', 'Accessories', 1500),
    ('Monitor', 'Electronics', 12000);

INSERT INTO
    orders (customer_id, order_date)
VALUES
    (1, '2026-01-10'),
    (2, '2026-01-15'),
    (1, '2026-02-05'),
    (3, '2026-02-10'),
    (4, '2026-03-01'),
    (1, '2026-03-05'),
    (2, '2026-03-10'),
    (5, '2026-03-15'),
    (3, '2026-03-20'),
    (1, '2026-04-01');

INSERT INTO
    order_items (order_id, product_id, quantity, unit_price)
VALUES
    (1, 1, 1, 50000),
    (1, 3, 2, 2000),
    (2, 2, 1, 20000),
    (3, 1, 1, 50000),
    (4, 4, 2, 1500),
    (5, 5, 1, 12000),
    (6, 2, 2, 20000),
    (7, 3, 3, 2000),
    (8, 1, 1, 50000),
    (9, 5, 2, 12000),
    (10, 2, 1, 20000);

INSERT INTO
    payments (order_id, payment_date, payment_amount)
VALUES
    (1, '2026-01-10', 54000),
    (2, '2026-01-15', 20000),
    (3, '2026-02-05', 50000),
    (5, '2026-03-01', 12000),
    (6, '2026-03-05', 40000),
    (8, '2026-03-15', 50000),
    (9, '2026-03-20', 24000);

SELECT
    p.product_name,
    SUM(oi.quantity * oi.unit_price) AS total_revenue
FROM
    products p
    JOIN order_items oi ON p.product_id = oi.product_id
GROUP BY
    p.product_id,
    p.product_name
ORDER BY
    total_revenue DESC
LIMIT
    5;

SELECT
    DATE_FORMAT(o.order_date, '%Y-%m') AS sales_month,
    SUM(oi.quantity * oi.unit_price) AS monthly_sales
FROM
    orders o
    JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY
    DATE_FORMAT(o.order_date, '%Y-%m')
ORDER BY
    sales_month;

SELECT
    c.customer_name,
    COUNT(o.order_id) AS total_orders
FROM
    customers c
    JOIN orders o ON c.customer_id = o.customer_id
GROUP BY
    c.customer_id,
    c.customer_name
HAVING
    COUNT(o.order_id) > 3;

SELECT
    c.city,
    ROUND(AVG(order_total), 2) AS average_basket_value
FROM
    customers c
    JOIN orders o ON c.customer_id = o.customer_id
    JOIN (
        SELECT
            order_id,
            SUM(quantity * unit_price) AS order_total
        FROM
            order_items
        GROUP BY
            order_id
    ) oi ON o.order_id = oi.order_id
GROUP BY
    c.city;

SELECT
    o.order_id,
    o.order_date,
    p.payment_id,
    p.payment_amount
FROM
    orders o
    LEFT JOIN payments p ON o.order_id = p.order_id
WHERE
    p.payment_id IS NULL;

SELECT
    c.customer_id,
    c.customer_name,
    c.city
FROM
    customers c
    LEFT JOIN orders o ON c.customer_id = o.customer_id
WHERE
    o.order_id IS NULL;

SELECT
    p.category,
    SUM(oi.quantity * oi.unit_price) AS category_revenue,
    ROUND(
        SUM(oi.quantity * oi.unit_price) * 100 / (
            SELECT
                SUM(quantity * unit_price)
            FROM
                order_items
        ),
        2
    ) AS revenue_percentage
FROM
    products p
    JOIN order_items oi ON p.product_id = oi.product_id
GROUP BY
    p.category;

SELECT
    customer_id,
    UPPER(customer_name) AS customer_name_uppercase,
    city
FROM
    customers;

SELECT
    customer_id,
    CONCAT(customer_name, ' from ', city) AS customer_details
FROM
    customers;

SELECT
    order_id,
    order_date,
    DATEDIFF(CURDATE(), order_date) AS days_since_order
FROM
    orders;

SELECT
    order_id,
    DATE_FORMAT(order_date, '%d-%M-%Y') AS formatted_order_date
FROM
    orders;

SELECT
    product_name,
    price,
    ROUND(price, 0) AS rounded_price
FROM
    products;

-- TASK 3: Demonstrating NULL Behaviour
SELECT
    COUNT(*) AS total_orders,
    COUNT(p.payment_amount) AS paid_orders,
    SUM(p.payment_amount) AS total_payment,
    AVG(p.payment_amount) AS average_payment
FROM
    orders o
    LEFT JOIN payments p ON o.order_id = p.order_id;

SELECT
    o.order_id,
    p.payment_amount
FROM
    orders o
    LEFT JOIN payments p ON o.order_id = p.order_id;

-- TASK 4: Difference Between WHERE and HAVING
SELECT
    c.customer_name,
    COUNT(o.order_id) AS total_orders
FROM
    customers c
    JOIN orders o ON c.customer_id = o.customer_id
WHERE
    o.order_date >= '2026-01-01'
GROUP BY
    c.customer_id,
    c.customer_name
HAVING
    COUNT(o.order_id) > 3;

SELECT
    *
FROM
    orders
WHERE
    order_date >= '2026-03-01';

SELECT
    customer_id,
    COUNT(order_id) AS total_orders
FROM
    orders
GROUP BY
    customer_id
HAVING
    COUNT(order_id) > 3;