-- 22. How much refurbished business came from each channel?
-- Both shares use the refurbished subset. Each order appears once.
WITH channels AS (
    SELECT
        sales_channel,
        COUNT(*) AS orders,
        SUM(subtotal_usd::numeric) AS revenue_usd
    FROM techrevive_2027.orders_2027
    WHERE order_date >= DATE '2027-01-01'
      AND order_date <  DATE '2028-01-01'
      AND primary_category = 'Refurbished'
    GROUP BY sales_channel
)
SELECT
    sales_channel,
    orders,
    ROUND(100.0 * orders / SUM(orders) OVER (), 2) AS order_share_pct,
    ROUND(revenue_usd, 2) AS revenue_usd,
    ROUND(100.0 * revenue_usd / NULLIF(SUM(revenue_usd) OVER (), 0), 2)
        AS revenue_share_pct,
    ROUND(revenue_usd / orders, 2) AS aov_usd
FROM channels
ORDER BY revenue_usd DESC;
