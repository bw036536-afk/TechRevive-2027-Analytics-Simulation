-- 26. How does core business compare in months with and without a release?
-- Keep the release calendar independent of core orders, then average over
-- months. Core AOV is pooled revenue divided by pooled order count.
WITH months AS (
    SELECT make_date(2027, m, 1) AS month_start
    FROM generate_series(1, 12) AS g(m)
),
monthly AS (
    SELECT
        m.month_start,
        EXISTS (
            SELECT 1
            FROM techrevive_2027.releases_2027 AS r
            WHERE r.release_date >= m.month_start
              AND r.release_date <  m.month_start + INTERVAL '1 month'
              AND r.category IN ('Premium', 'Masterpiece')
        ) AS has_release,
        COUNT(o.order_id) AS core_orders,
        COALESCE(SUM(o.subtotal_usd::numeric), 0) AS core_sales
    FROM months AS m
    LEFT JOIN techrevive_2027.orders_2027 AS o
        ON o.order_date >= m.month_start
       AND o.order_date <  m.month_start + INTERVAL '1 month'
       AND o.primary_category NOT IN ('Premium', 'Masterpiece')
    GROUP BY m.month_start
)
SELECT
    CASE WHEN has_release THEN 'Release' ELSE 'No release' END AS month_type,
    COUNT(*) AS months,
    SUM(core_orders) AS core_orders,
    ROUND(AVG(core_orders), 2) AS avg_core_orders_per_month,
    ROUND(SUM(core_sales), 2) AS core_revenue_usd,
    ROUND(AVG(core_sales), 2) AS avg_monthly_core_revenue_usd,
    ROUND(SUM(core_sales) / NULLIF(SUM(core_orders), 0), 2) AS core_aov_usd
FROM monthly
GROUP BY has_release
ORDER BY has_release DESC;
