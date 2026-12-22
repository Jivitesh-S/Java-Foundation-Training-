USE day9_telecom;

DROP PROCEDURE IF EXISTS sp_recharge;

CREATE PROCEDURE sp_recharge (
    IN p_subscriber_id INT,
    IN p_amount DECIMAL(10, 2),
    OUT p_new_balance DECIMAL(10, 2)
) BEGIN DECLARE v_plan_id INT;

DECLARE v_validity INT;

DECLARE EXIT
HANDLER FOR SQLEXCEPTION BEGIN
ROLLBACK;

RESIGNAL;

END;

START TRANSACTION;

IF p_amount <= 0 THEN SIGNAL SQLSTATE '45000'
SET
    MESSAGE_TEXT = 'Invalid recharge amount';

END IF;

IF NOT EXISTS (
    SELECT
        1
    FROM
        subscribers
    WHERE
        subscriber_id = p_subscriber_id
        AND subscriber_type = 'PREPAID'
) THEN SIGNAL SQLSTATE '45000'
SET
    MESSAGE_TEXT = 'Invalid prepaid subscriber';

END IF;

SELECT
    plan_id INTO v_plan_id
FROM
    subscribers
WHERE
    subscriber_id = p_subscriber_id FOR
UPDATE;

SELECT
    validity_days INTO v_validity
FROM
    plans
WHERE
    plan_id = v_plan_id;

UPDATE subscribers
SET
    balance = balance + p_amount,
    validity_end_date = DATE_ADD(
        GREATEST(validity_end_date, CURDATE()),
        INTERVAL v_validity DAY
    )
WHERE
    subscriber_id = p_subscriber_id;

INSERT INTO
    recharge_history (subscriber_id, recharge_amount, recharge_date)
VALUES
    (p_subscriber_id, p_amount, CURDATE());

SELECT
    balance INTO p_new_balance
FROM
    subscribers
WHERE
    subscriber_id = p_subscriber_id;

COMMIT;

END;

CALL sp_recharge (101, 199.00, @new_balance);

SELECT
    @new_balance AS updated_balance;

DROP FUNCTION IF EXISTS fn_validity_days_left;

CREATE FUNCTION fn_validity_days_left (p_subscriber_id INT) RETURNS INT NOT DETERMINISTIC READS SQL DATA BEGIN DECLARE v_days_left INT DEFAULT 0;

SELECT
    COALESCE(DATEDIFF(validity_end_date, CURDATE()), 0) INTO v_days_left
FROM
    subscribers
WHERE
    subscriber_id = p_subscriber_id;

RETURN v_days_left;

END;

SELECT
    subscriber_id,
    subscriber_name,
    fn_validity_days_left (subscriber_id) AS days_left
FROM
    subscribers;