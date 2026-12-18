-- How many customers placed a second order, and how long did they take?
-- Use a DATE for order_date and an MDY date setting for the original date literals.
-- The first result after inspection lists one interval per repeat customer.
-- The final query summarizes those intervals. Same-day purchases count as zero days.

SELECT * FROM techrevive_2027.orders_2027;

WITH CTE_purchase_dates AS (
    SELECT
        customer_id,
        MIN(
            CASE
                WHEN customer_order_number = 1
                THEN CAST(order_date AS DATE)
            END
        ) AS first_order_date,
        MIN(
            CASE
                WHEN customer_order_number = 2
                THEN CAST(order_date AS DATE)
            END
        ) AS second_order_date
    FROM techrevive_2027.orders_2027
    WHERE order_date >= '01/01/2027'
        AND order_date <= '12/31/2027'
    GROUP BY customer_id
), CTE_order_diff AS (
    SELECT
        customer_id,
        first_order_date,
        second_order_date,
        second_order_date - first_order_date AS order_diff_days
    FROM CTE_purchase_dates
    WHERE first_order_date IS NOT NULL
        AND second_order_date IS NOT NULL
    ORDER BY customer_id
)

SELECT * FROM CTE_order_diff;

-- Repeat the CTEs so the summary can run independently.
WITH CTE_purchase_dates AS (
    SELECT
        customer_id,
        MIN(
            CASE
                WHEN customer_order_number = 1
                THEN CAST(order_date AS DATE)
            END
        ) AS first_order_date,
        MIN(
            CASE
                WHEN customer_order_number = 2
                THEN CAST(order_date AS DATE)
            END
        ) AS second_order_date
    FROM techrevive_2027.orders_2027
    WHERE order_date >= '01/01/2027'
        AND order_date <= '12/31/2027'
    GROUP BY customer_id
), CTE_order_diff AS (
    SELECT
        customer_id,
        first_order_date,
        second_order_date,
        second_order_date - first_order_date AS order_diff_days
    FROM CTE_purchase_dates
    WHERE first_order_date IS NOT NULL
        AND second_order_date IS NOT NULL
    ORDER BY customer_id
)

SELECT
    COUNT(*) AS repeat_customers,
    MIN(order_diff_days) AS min_num_days_between,
    MAX(order_diff_days) AS max_num_days_between,
    ROUND(AVG(order_diff_days), 2) AS avg_num_days_between
FROM CTE_order_diff;
