-- 23. How do average monthly sales and order value vary by release type?
-- Start with all 12 calendar months. Collapse the schedule before joining
-- so multiple launches in one month cannot multiply orders.
WITH months AS (
    SELECT make_date(2027, m, 1) AS month_start
    FROM generate_series(1, 12) AS g(m)
),
schedule AS (
    SELECT
        DATE_TRUNC('month', release_date)::date AS month_start,
        STRING_AGG(DISTINCT category, ' + ' ORDER BY category) AS release_type
    FROM techrevive_2027.releases_2027
    WHERE release_date >= DATE '2027-01-01'
      AND release_date <  DATE '2028-01-01'
      AND category IN ('Premium', 'Masterpiece')
    GROUP BY 1
),
monthly AS (
    SELECT
        m.month_start,
        COALESCE(s.release_type, 'No release') AS release_type,
        COUNT(o.order_id) AS orders,
        COALESCE(SUM(o.subtotal_usd::numeric), 0) AS sales
    FROM months AS m
    LEFT JOIN schedule AS s USING (month_start)
    LEFT JOIN techrevive_2027.orders_2027 AS o
        ON o.order_date >= m.month_start
       AND o.order_date <  m.month_start + INTERVAL '1 month'
    GROUP BY m.month_start, s.release_type
)
SELECT
    release_type,
    COUNT(*) AS months,
    SUM(orders) AS orders,
    ROUND(SUM(sales), 2) AS revenue_usd,
    ROUND(AVG(sales), 2) AS avg_monthly_revenue_usd,
    ROUND(SUM(sales) / NULLIF(SUM(orders), 0), 2) AS aov_usd
FROM monthly
GROUP BY release_type
ORDER BY avg_monthly_revenue_usd DESC;
