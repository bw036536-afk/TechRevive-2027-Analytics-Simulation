-- 24. What share of all orders and revenue came from limited releases?
-- Match the existing Power BI definition of core and limited orders.
WITH segments AS (
    SELECT
        CASE WHEN primary_category IN ('Premium', 'Masterpiece')
             THEN 'Limited Releases' ELSE 'Core Business' END AS segment,
        COUNT(*) AS orders,
        SUM(subtotal_usd::numeric) AS revenue_usd
    FROM techrevive_2027.orders_2027
    WHERE order_date >= DATE '2027-01-01'
      AND order_date <  DATE '2028-01-01'
    GROUP BY 1
)
SELECT
    segment,
    orders,
    ROUND(100.0 * orders / SUM(orders) OVER (), 2) AS order_share_pct,
    ROUND(revenue_usd, 2) AS revenue_usd,
    ROUND(100.0 * revenue_usd / NULLIF(SUM(revenue_usd) OVER (), 0), 2)
        AS revenue_share_pct,
    ROUND(revenue_usd / orders, 2) AS aov_usd
FROM segments
ORDER BY revenue_usd DESC;
