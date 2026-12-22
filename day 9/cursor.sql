
USE day9_telecom;

DROP PROCEDURE IF EXISTS sp_low_balance_cursor;

CREATE PROCEDURE sp_low_balance_cursor()
BEGIN
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_subscriber_id INT;

    DECLARE subscriber_cursor CURSOR FOR
        SELECT subscriber_id
        FROM subscribers
        WHERE subscriber_type = 'PREPAID'
        AND balance < 50;

    DECLARE CONTINUE HANDLER FOR NOT FOUND
        SET v_done = 1;

    OPEN subscriber_cursor;

    read_loop: LOOP
        FETCH subscriber_cursor INTO v_subscriber_id;

        IF v_done = 1 THEN
            LEAVE read_loop;
        END IF;

        INSERT INTO notifications
            (subscriber_id, message, notification_date)
        VALUES
            (v_subscriber_id,
             'Your balance is below 50 units. Please recharge.',
             CURDATE());
    END LOOP;

    CLOSE subscriber_cursor;
END;
CALL sp_low_balance_cursor();

SELECT * FROM notifications;

-- Set-based approach
INSERT INTO notifications
    (subscriber_id, message, notification_date)
SELECT
    subscriber_id,
    'Your balance is below 50 units. Please recharge.',
    CURDATE()
FROM subscribers
WHERE subscriber_type = 'PREPAID'
AND balance < 50;

-- Display notifications
SELECT * FROM notifications;

SET @start_time = NOW(6);

CALL sp_low_balance_cursor();

SET @end_time = NOW(6);

SELECT TIMESTAMPDIFF(
    MICROSECOND,
    @start_time,
    @end_time
) AS cursor_time_microseconds;
SET @start_time = NOW(6);

INSERT INTO notifications
    (subscriber_id, message, notification_date)
SELECT
    subscriber_id,
    'Your balance is below 50 units. Please recharge.',
    CURDATE()
FROM subscribers
WHERE subscriber_type = 'PREPAID'
AND balance < 50;

SET @end_time = NOW(6);

SELECT TIMESTAMPDIFF(
    MICROSECOND,
    @start_time,
    @end_time
) AS set_based_time_microseconds;