CREATE DATABASE day9_telecom;

USE day9_telecom;

-- 1. Recharge plans
CREATE TABLE plans (
    plan_id INT PRIMARY KEY,
    plan_name VARCHAR(50),
    amount DECIMAL(10, 2),
    validity_days INT
);

-- 2. Subscribers
CREATE TABLE subscribers (
    subscriber_id INT PRIMARY KEY,
    subscriber_name VARCHAR(100),
    phone_number VARCHAR(15),
    subscriber_type VARCHAR(20),
    balance DECIMAL(10, 2),
    plan_id INT,
    validity_end_date DATE,
    FOREIGN KEY (plan_id) REFERENCES plans (plan_id)
);

-- 3. Recharge history
CREATE TABLE recharge_history (
    recharge_id INT PRIMARY KEY AUTO_INCREMENT,
    subscriber_id INT,
    recharge_amount DECIMAL(10, 2),
    recharge_date DATE,
    FOREIGN KEY (subscriber_id) REFERENCES subscribers (subscriber_id)
);

-- 4. Notifications
CREATE TABLE notifications (
    notification_id INT PRIMARY KEY AUTO_INCREMENT,
    subscriber_id INT,
    message VARCHAR(255),
    notification_date DATE,
    FOREIGN KEY (subscriber_id) REFERENCES subscribers (subscriber_id)
);

show tables;

-- Insert recharge plans
INSERT INTO
    plans
VALUES
    (1, 'Basic', 199.00, 28),
    (2, 'Standard', 399.00, 56),
    (3, 'Premium', 599.00, 84);

-- Insert subscribers
INSERT INTO
    subscribers
VALUES
    (
        101,
        'Arun',
        '9876543210',
        'PREPAID',
        25.00,
        1,
        '2027-01-15'
    ),
    (
        102,
        'Priya',
        '9876543211',
        'PREPAID',
        150.00,
        2,
        '2027-02-10'
    ),
    (
        103,
        'Rahul',
        '9876543212',
        'POSTPAID',
        10.00,
        1,
        '2027-01-20'
    ),
    (
        104,
        'Divya',
        '9876543213',
        'PREPAID',
        40.00,
        3,
        '2027-03-15'
    ),
    (
        105,
        'Kumar',
        '9876543214',
        'PREPAID',
        75.00,
        1,
        '2027-01-25'
    );

-- Verify inserted data
SELECT
    *
FROM
    plans;

SELECT
    *
FROM
    subscribers;

-- View 1: Prepaid subscribers only
CREATE VIEW vw_prepaid_subscribers AS
SELECT
    subscriber_id,
    subscriber_name,
    subscriber_type,
    balance,
    plan_id,
    validity_end_date
FROM
    subscribers
WHERE
    subscriber_type = 'PREPAID';

-- View 2: Recharge summary
CREATE VIEW vw_recharge_summary AS
SELECT
    s.subscriber_id,
    s.subscriber_name,
    COUNT(r.recharge_id) AS total_recharges,
    COALESCE(SUM(r.recharge_amount), 0) AS total_recharge_amount
FROM
    subscribers s
    LEFT JOIN recharge_history r ON s.subscriber_id = r.subscriber_id
WHERE
    s.subscriber_type = 'PREPAID'
GROUP BY
    s.subscriber_id,
    s.subscriber_name;

-- Display both views
SELECT
    *
FROM
    vw_prepaid_subscribers;

SELECT
    *
FROM
    vw_recharge_summary;