-- Clinic Management System - Analytical Queries

-- 1. Find the revenue we got from each sales channel in a given year

-- Replace :year_param with the desired year, e.g., 2021
SELECT
    cs.sales_channel,
    SUM(cs.amount) AS total_revenue
FROM clinic_sales cs
WHERE YEAR(cs.datetime) = :year_param
GROUP BY cs.sales_channel
ORDER BY total_revenue DESC;


-- 2. Find top 10 the most valuable customers for a given year

WITH customer_revenue AS (
    SELECT
        cs.uid,
        SUM(cs.amount) AS total_revenue
    FROM clinic_sales cs
    WHERE YEAR(cs.datetime) = :year_param
    GROUP BY cs.uid
)
SELECT
    cr.uid,
    c.name,
    c.mobile,
    cr.total_revenue
FROM customer_revenue cr
JOIN customer c
    ON c.uid = cr.uid
ORDER BY cr.total_revenue DESC
LIMIT 10;


-- 3. Find month wise revenue, expense, profit, status (profitable / not-profitable)
--    for a given year

WITH revenue_by_month AS (
    SELECT
        YEAR(cs.datetime)  AS yr,
        MONTH(cs.datetime) AS mn,
        SUM(cs.amount)     AS revenue
    FROM clinic_sales cs
    WHERE YEAR(cs.datetime) = :year_param
    GROUP BY YEAR(cs.datetime), MONTH(cs.datetime)
),
expenses_by_month AS (
    SELECT
        YEAR(e.datetime)  AS yr,
        MONTH(e.datetime) AS mn,
        SUM(e.amount)     AS expenses
    FROM expenses e
    WHERE YEAR(e.datetime) = :year_param
    GROUP BY YEAR(e.datetime), MONTH(e.datetime)
)
SELECT
    COALESCE(r.yr, e.yr) AS year,
    COALESCE(r.mn, e.mn) AS month,
    COALESCE(r.revenue, 0) AS revenue,
    COALESCE(e.expenses, 0) AS expenses,
    COALESCE(r.revenue, 0) - COALESCE(e.expenses, 0) AS profit,
    CASE
        WHEN COALESCE(r.revenue, 0) - COALESCE(e.expenses, 0) > 0
            THEN 'profitable'
        ELSE 'not-profitable'
    END AS status
FROM revenue_by_month r
FULL OUTER JOIN expenses_by_month e
    ON r.yr = e.yr
   AND r.mn = e.mn
ORDER BY year, month;


-- 4. For each city find the most profitable clinic for a given month

-- Assume parameters :year_param and :month_param

WITH clinic_profit AS (
    -- Revenue per clinic
    SELECT
        cs.cid,
        SUM(cs.amount) AS revenue
    FROM clinic_sales cs
    WHERE YEAR(cs.datetime) = :year_param
      AND MONTH(cs.datetime) = :month_param
    GROUP BY cs.cid
),
clinic_expenses AS (
    SELECT
        e.cid,
        SUM(e.amount) AS expenses
    FROM expenses e
    WHERE YEAR(e.datetime) = :year_param
      AND MONTH(e.datetime) = :month_param
    GROUP BY e.cid
),
profit_join AS (
    SELECT
        c.cid,
        c.clinic_name,
        c.city,
        c.state,
        COALESCE(cp.revenue, 0)  AS revenue,
        COALESCE(ce.expenses, 0) AS expenses,
        COALESCE(cp.revenue, 0) - COALESCE(ce.expenses, 0) AS profit
    FROM clinics c
    LEFT JOIN clinic_profit cp
        ON cp.cid = c.cid
    LEFT JOIN clinic_expenses ce
        ON ce.cid = c.cid
),
ranked AS (
    SELECT
        city,
        cid,
        clinic_name,
        profit,
        ROW_NUMBER() OVER (
            PARTITION BY city
            ORDER BY profit DESC
        ) AS rn
    FROM profit_join
)
SELECT
    city,
    cid,
    clinic_name,
    profit
FROM ranked
WHERE rn = 1
ORDER BY city;


-- 5. For each state find the second least profitable clinic for a given month

WITH ranked_state AS (
    SELECT
        state,
        cid,
        clinic_name,
        profit,
        ROW_NUMBER() OVER (
            PARTITION BY state
            ORDER BY profit ASC
        ) AS rn
    FROM profit_join   -- reuse CTE defined above (clinic profit for given year & month)
)
SELECT
    state,
    cid,
    clinic_name,
    profit
FROM ranked_state
WHERE rn = 2
ORDER BY state, profit;


