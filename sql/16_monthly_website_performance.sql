-- 16. How did traffic and conversion change each month in 2027?
-- One row in the source represents one session. A visitor can return on another day.
-- Count distinct visitors within each month and calculate conversion from the totals.

SELECT
    DATE_TRUNC('month', s.date)::date AS month_start,
    COUNT(*) AS sessions,
    COUNT(DISTINCT s.visitor_id) AS unique_visitors,
    SUM(s.pageviews) AS pageviews,
    ROUND(AVG(s.pageviews), 2) AS pageviews_per_session,
    COUNT(*) FILTER (WHERE s.completed_checkout) AS completed_purchases,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE s.completed_checkout) / COUNT(*),
        4
    ) AS conversion_rate_pct
FROM techrevive_2027.website_sessions_2027 AS s
WHERE s.sales_channel = 'Online Store'
  AND s.date >= DATE '2027-01-01'
  AND s.date <  DATE '2028-01-01'
GROUP BY DATE_TRUNC('month', s.date)::date
ORDER BY month_start;
