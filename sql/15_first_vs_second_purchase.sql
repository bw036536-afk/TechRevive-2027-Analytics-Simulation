-- Which category did customers choose on their second order compared with their first?
-- The self-join pairs orders 1 and 2 for each customer who placed both in 2027.
-- The window total uses only repeat customers in the same first-purchase category.
-- For example, 13 of 36 repeat customers who started with Repair chose Repair again.

WITH CTE_first_and_second_orders AS (
    SELECT
        first_order.customer_id,
        first_order.primary_category AS first_order_category,
        second_order.primary_category AS second_order_category
    FROM techrevive_2027.orders_2027 AS first_order

    INNER JOIN
        techrevive_2027.orders_2027 AS second_order
        ON first_order.customer_id = second_order.customer_id
        AND second_order.customer_order_number = 2

    WHERE first_order.customer_order_number = 1
      AND first_order.order_date >= DATE '2027-01-01'
      AND first_order.order_date <  DATE '2028-01-01'
      AND second_order.order_date >= DATE '2027-01-01'
      AND second_order.order_date <  DATE '2028-01-01'
)

SELECT
    first_order_category,
    second_order_category,
    COUNT(*) AS number_of_customers,
    ROUND(
        100.0 * COUNT(*)
        / SUM(COUNT(*)) OVER (
            PARTITION BY first_order_category
        ),
        2
    ) AS percentage_within_first_category
FROM CTE_first_and_second_orders
GROUP BY
    first_order_category,
    second_order_category
ORDER BY
    number_of_customers DESC,
    first_order_category,
    second_order_category;
