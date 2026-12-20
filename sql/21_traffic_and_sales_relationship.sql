-- 21. When traffic rose, did orders and revenue rise too?
-- Aggregate each table to one row per month before joining. The session file
-- covers every day of 2027, so it provides all twelve months for the comparison.

WITH traffic AS (
    SELECT
        DATE_TRUNC('month', s.date)::date AS month_start,
        COUNT(*) AS sessions,
        COUNT(*) FILTER (WHERE s.completed_checkout) AS converted_sessions
    FROM techrevive_2027.website_sessions_2027 AS s
    WHERE s.sales_channel = 'Online Store'
      AND s.date >= DATE '2027-01-01'
      AND s.date <  DATE '2028-01-01'
    GROUP BY DATE_TRUNC('month', s.date)::date
),
sales AS (
    SELECT
        DATE_TRUNC('month', order_date)::date AS month_start,
        COUNT(*) AS orders,
        SUM(subtotal_usd) AS revenue_usd
    FROM techrevive_2027.orders_2027
    WHERE sales_channel = 'Online Store'
      AND order_date >= DATE '2027-01-01'
      AND order_date <  DATE '2028-01-01'
    GROUP BY DATE_TRUNC('month', order_date)::date
),
monthly AS (
    SELECT
        t.month_start, t.sessions, t.converted_sessions,
        COALESCE(s.orders, 0) AS orders,
        COALESCE(s.revenue_usd, 0) AS revenue_usd
    FROM traffic AS t
    LEFT JOIN sales AS s USING (month_start)
),
comparison AS (
    SELECT
        monthly.*,
        LAG(sessions) OVER chronological AS prior_sessions,
        LAG(orders) OVER chronological AS prior_orders,
        LAG(revenue_usd) OVER chronological AS prior_revenue
    FROM monthly
    WINDOW chronological AS (ORDER BY month_start)
)
-- January has no prior month. A zero baseline also leaves percent growth undefined.
-- Flags compare the original totals before any rounding.
SELECT
    month_start, sessions, orders,
    ROUND(revenue_usd, 2) AS revenue_usd,
    ROUND(100.0 * converted_sessions / NULLIF(sessions, 0), 4) AS conversion_rate_pct,
    ROUND(100.0 * (sessions - prior_sessions) / NULLIF(prior_sessions, 0), 2) AS traffic_growth_pct,
    ROUND(100.0 * (orders - prior_orders) / NULLIF(prior_orders, 0), 2) AS order_growth_pct,
    ROUND(100.0 * (revenue_usd - prior_revenue) / NULLIF(prior_revenue, 0), 2) AS revenue_growth_pct,
    sessions > prior_sessions AND orders < prior_orders AS traffic_up_orders_down,
    sessions > prior_sessions AND revenue_usd < prior_revenue AS traffic_up_revenue_down
FROM comparison
ORDER BY month_start;
