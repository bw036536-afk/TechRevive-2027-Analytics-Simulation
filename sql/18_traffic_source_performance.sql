-- 18. Which referrers brought visitors, completed purchases and revenue?
-- Every converted session has one matching order in this simulation.
-- Keep the order filters in ON so sessions with no purchase stay in the denominator.
-- Use order subtotals once per order, including any Mail-In Kit.

SELECT
    s.referrer_source,
    s.referrer_name,
    COUNT(*) AS sessions,
    COUNT(DISTINCT s.visitor_id) AS unique_visitors,
    COUNT(*) FILTER (WHERE s.completed_checkout) AS completed_purchases,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE s.completed_checkout) / COUNT(*),
        4
    ) AS conversion_rate_pct,
    ROUND(COALESCE(SUM(o.subtotal_usd), 0), 2) AS revenue_usd,
    ROUND(COALESCE(SUM(o.subtotal_usd), 0) / COUNT(*), 2) AS revenue_per_session_usd
FROM techrevive_2027.website_sessions_2027 AS s
LEFT JOIN techrevive_2027.orders_2027 AS o
    ON o.order_id = s.order_id
   AND o.session_id = s.session_id
   AND o.sales_channel = 'Online Store'
   AND s.completed_checkout
WHERE s.sales_channel = 'Online Store'
  AND s.date >= DATE '2027-01-01'
  AND s.date <  DATE '2028-01-01'
GROUP BY s.referrer_source, s.referrer_name
ORDER BY revenue_usd DESC, s.referrer_name;
