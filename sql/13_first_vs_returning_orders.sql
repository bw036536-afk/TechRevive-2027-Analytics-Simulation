-- How much revenue and order volume came from first and repeat purchases?
-- Inspect the item rows, then exclude Mail-In Kits to isolate primary purchases.
-- Each order has one remaining row in this dataset. COUNT(order_id) relies on that.
-- Page 5 includes kit revenue in the order subtotal, so the sales totals differ.

SELECT * FROM techrevive_2027.sales_2027_flat;

SELECT
    customer_type,
    COUNT(order_id) AS numOrders,
    SUM(line_total_usd) AS revenue
FROM techrevive_2027.sales_2027_flat
WHERE variant_title != 'Mail-In Kit'
GROUP BY customer_type
ORDER BY numOrders DESC;
