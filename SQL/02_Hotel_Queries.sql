-- Hotel Management System - Analytical Queries

-- 1. For every user in the system, get the user_id and last booked room_no
-- (Assuming we want the room from the most recent booking_date per user)

SELECT t.user_id,
       t.room_no
FROM (
    SELECT
        b.user_id,
        b.room_no,
        b.booking_date,
        ROW_NUMBER() OVER (
            PARTITION BY b.user_id
            ORDER BY b.booking_date DESC
        ) AS rn
    FROM bookings b
) t
WHERE t.rn = 1;


-- 2. Get booking_id and total billing amount of every booking
--    created in November 2021
--    (Assuming "created in November 2021" refers to bookings.booking_date)

SELECT
    b.booking_id,
    SUM(bc.item_quantity * i.item_rate) AS total_billing_amount
FROM bookings b
JOIN booking_commercials bc
    ON bc.booking_id = b.booking_id
JOIN items i
    ON i.item_id = bc.item_id
WHERE YEAR(b.booking_date) = 2021
  AND MONTH(b.booking_date) = 11
GROUP BY b.booking_id;


-- 3. Get bill_id and bill amount of all the bills raised in October 2021
--    having bill amount > 1000

SELECT
    bc.bill_id,
    SUM(bc.item_quantity * i.item_rate) AS bill_amount
FROM booking_commercials bc
JOIN items i
    ON i.item_id = bc.item_id
WHERE YEAR(bc.bill_date) = 2021
  AND MONTH(bc.bill_date) = 10
GROUP BY bc.bill_id
HAVING SUM(bc.item_quantity * i.item_rate) > 1000;


-- 4. Determine the most ordered and least ordered item of each month of year 2021
--    "Ordered" defined by total quantity in that month, based on bill_date

WITH item_monthly_qty AS (
    SELECT
        YEAR(bc.bill_date)  AS yr,
        MONTH(bc.bill_date) AS mn,
        bc.item_id,
        i.item_name,
        SUM(bc.item_quantity) AS total_qty
    FROM booking_commercials bc
    JOIN items i
        ON i.item_id = bc.item_id
    WHERE YEAR(bc.bill_date) = 2021
    GROUP BY
        YEAR(bc.bill_date),
        MONTH(bc.bill_date),
        bc.item_id,
        i.item_name
),
ranked AS (
    SELECT
        yr,
        mn,
        item_id,
        item_name,
        total_qty,
        RANK() OVER (
            PARTITION BY yr, mn
            ORDER BY total_qty DESC
        ) AS rk_desc,
        RANK() OVER (
            PARTITION BY yr, mn
            ORDER BY total_qty ASC
        ) AS rk_asc
    FROM item_monthly_qty
)
SELECT
    yr        AS year,
    mn        AS month,
    item_id,
    item_name,
    total_qty,
    CASE
        WHEN rk_desc = 1 THEN 'most_ordered'
        WHEN rk_asc  = 1 THEN 'least_ordered'
    END AS order_category
FROM ranked
WHERE rk_desc = 1
   OR rk_asc  = 1
ORDER BY yr, mn, order_category, item_name;


-- 5. Find the customers with the second highest bill value of each month of year 2021

WITH bill_amounts AS (
    SELECT
        YEAR(bc.bill_date)  AS yr,
        MONTH(bc.bill_date) AS mn,
        bc.bill_id,
        b.user_id,
        SUM(bc.item_quantity * i.item_rate) AS bill_amount
    FROM booking_commercials bc
    JOIN items i
        ON i.item_id = bc.item_id
    JOIN bookings b
        ON b.booking_id = bc.booking_id
    WHERE YEAR(bc.bill_date) = 2021
    GROUP BY
        YEAR(bc.bill_date),
        MONTH(bc.bill_date),
        bc.bill_id,
        b.user_id
),
ranked_bills AS (
    SELECT
        yr,
        mn,
        bill_id,
        user_id,
        bill_amount,
        RANK() OVER (
            PARTITION BY yr, mn
            ORDER BY bill_amount DESC
        ) AS bill_rank
    FROM bill_amounts
)
SELECT
    rb.yr        AS year,
    rb.mn        AS month,
    rb.bill_id,
    rb.bill_amount,
    u.user_id,
    u.name AS customer_name
FROM ranked_bills rb
JOIN users u
    ON u.user_id = rb.user_id
WHERE rb.bill_rank = 2
ORDER BY rb.yr, rb.mn, rb.bill_amount DESC;


