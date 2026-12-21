-- DAY 8: RETAIL INVENTORY RESERVATION
-- TASK 2: PRODUCTS BELOW CATEGORY AVERAGE STOCK
USE day8_retail;

SELECT
    p.product_id,
    p.product_name,
    p.category,
    p.stock
FROM
    products p
WHERE
    p.stock < (
        SELECT
            AVG(p2.stock)
        FROM
            products p2
        WHERE
            p2.category = p.category
    );

-- TASK 3: ADD SAMPLE SALES DATA
USE day8_retail;

INSERT INTO
    orders
VALUES
    (102, 'Priya', CURDATE(), 100000),
    (103, 'Rahul', CURDATE(), 60000),
    (104, 'Divya', CURDATE(), 20000),
    (105, 'Kumar', CURDATE(), 12000);

INSERT INTO
    order_items
VALUES
    (2, 102, 2, 5, 20000),
    (3, 103, 5, 3, 12000),
    (4, 104, 3, 10, 2000),
    (5, 105, 4, 8, 1500);

-- TASK 3: RANK PRODUCTS BY SALES WITHIN EACH CATEGORY
USE day8_retail;

WITH
    ProductSales AS (
        SELECT
            p.product_id,
            p.product_name,
            p.category,
            SUM(oi.quantity * oi.price) AS total_sales
        FROM
            products p
            JOIN order_items oi ON p.product_id = oi.product_id
        GROUP BY
            p.product_id,
            p.product_name,
            p.category
    ),
    RankedProducts AS (
        SELECT
            product_id,
            product_name,
            category,
            total_sales,
            RANK() OVER (
                PARTITION BY
                    category
                ORDER BY
                    total_sales DESC
            ) AS sales_rank
        FROM
            ProductSales
    )
SELECT
    *
FROM
    RankedProducts
WHERE
    sales_rank <= 3
ORDER BY
    category,
    sales_rank;

-- TASK 4: ADD MONTHLY SALES DATA
USE day8_retail;

INSERT INTO
    orders
VALUES
    (106, 'Arun', '2026-01-10', 50000),
    (107, 'Priya', '2026-02-10', 40000),
    (108, 'Rahul', '2026-03-10', 60000),
    (109, 'Divya', '2026-04-10', 30000),
    (110, 'Kumar', '2026-05-10', 70000);

-- TASK 4: MONTH-ON-MONTH SALES CHANGES
USE day8_retail;

WITH
    MonthlySales AS (
        SELECT
            DATE_FORMAT(order_date, '%Y-%m') AS sales_month,
            SUM(total_amount) AS monthly_sales
        FROM
            orders
        GROUP BY
            DATE_FORMAT(order_date, '%Y-%m')
    ),
    SalesComparison AS (
        SELECT
            sales_month,
            monthly_sales,
            LAG(monthly_sales) OVER (
                ORDER BY
                    sales_month
            ) AS previous_month_sales,
            LEAD(monthly_sales) OVER (
                ORDER BY
                    sales_month
            ) AS next_month_sales
        FROM
            MonthlySales
    )
SELECT
    sales_month,
    monthly_sales,
    previous_month_sales,
    next_month_sales,
    monthly_sales - previous_month_sales AS sales_change
FROM
    SalesComparison
ORDER BY
    sales_month;