-- 17. Which devices bring the most traffic, and which convert most often?
-- A device's traffic share uses all sessions. Its conversion rate uses only
-- sessions on that device. The two measures can have different leaders.

WITH devices AS (
    SELECT
        device_type,
        COUNT(*) AS sessions,
        COUNT(*) FILTER (WHERE completed_checkout) AS completed_purchases,
        AVG(pageviews) AS pageviews_per_session
    FROM techrevive_2027.website_sessions_2027
    WHERE sales_channel = 'Online Store'
      AND date >= DATE '2027-01-01'
      AND date <  DATE '2028-01-01'
    GROUP BY device_type
)
SELECT
    device_type,
    sessions,
    ROUND(100.0 * sessions / SUM(sessions) OVER (), 2) AS traffic_share_pct,
    completed_purchases,
    ROUND(100.0 * completed_purchases / sessions, 4) AS conversion_rate_pct,
    ROUND(pageviews_per_session, 2) AS pageviews_per_session
FROM devices
ORDER BY sessions DESC, device_type;
