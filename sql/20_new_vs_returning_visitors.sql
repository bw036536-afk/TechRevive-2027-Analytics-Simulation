-- 20. Do visitors behave differently on their first observed session and later visits?
-- A visitor ID represents a browser. A first visit may occur without an order.
-- No timestamps are available. The session ID breaks same-day ties consistently
-- but cannot establish the actual time of day.

WITH numbered_visits AS (
    SELECT
        visitor_id, pageviews, added_to_cart, reached_checkout, completed_checkout,
        ROW_NUMBER() OVER (
            PARTITION BY visitor_id
            ORDER BY date, session_id
        ) AS visitor_number
    FROM techrevive_2027.website_sessions_2027
    WHERE sales_channel = 'Online Store'
      AND date >= DATE '2027-01-01'
      AND date <  DATE '2028-01-01'
),
classified AS (
    SELECT
        CASE WHEN visitor_number = 1 THEN 'First visit' ELSE 'Return visit' END AS visit_type,
        pageviews, added_to_cart, reached_checkout, completed_checkout
    FROM numbered_visits
)
-- Each rate uses all sessions in its group, including visits with no cart.
SELECT
    visit_type,
    COUNT(*) AS sessions,
    ROUND(AVG(pageviews), 2) AS pageviews_per_session,
    ROUND(100.0 * COUNT(*) FILTER (WHERE added_to_cart) / COUNT(*), 4) AS add_to_cart_rate_pct,
    ROUND(100.0 * COUNT(*) FILTER (WHERE reached_checkout) / COUNT(*), 4) AS reached_checkout_rate_pct,
    COUNT(*) FILTER (WHERE completed_checkout) AS completed_purchases,
    ROUND(100.0 * COUNT(*) FILTER (WHERE completed_checkout) / COUNT(*), 4) AS conversion_rate_pct
FROM classified
GROUP BY visit_type
ORDER BY visit_type;
