-- 25. What fraction of monthly revenue came from limited releases?
-- Aggregate item revenue by order before joining to order subtotals.
-- This counts multi-line orders once and uses the actual purchase month.
WITH release_lines AS (
    SELECT
        i.order_id,
        SUM(i.line_total_usd::numeric) FILTER (WHERE r.category = 'Premium') AS premium,
        SUM(i.line_total_usd::numeric) FILTER (WHERE r.category = 'Masterpiece') AS masterpiece
    FROM techrevive_2027.order_items_2027 AS i
    JOIN techrevive_2027.releases_2027 AS r ON r.release_id = i.release_id
    WHERE r.category IN ('Premium', 'Masterpiece')
    GROUP BY i.order_id
),
monthly AS (
    SELECT
        DATE_TRUNC('month', o.order_date)::date AS month_start,
        COUNT(*) AS orders,
        SUM(o.subtotal_usd::numeric) AS total,
        COALESCE(SUM(l.premium), 0) AS premium,
        COALESCE(SUM(l.masterpiece), 0) AS masterpiece
    FROM techrevive_2027.orders_2027 AS o
    LEFT JOIN release_lines AS l ON l.order_id = o.order_id
    WHERE o.order_date >= DATE '2027-01-01'
      AND o.order_date <  DATE '2028-01-01'
    GROUP BY 1
)
SELECT
    month_start,
    orders,
    ROUND(total, 2) AS revenue_usd,
    ROUND(total / orders, 2) AS aov_usd,
    ROUND(total - premium - masterpiece, 2) AS core_usd,
    ROUND(premium, 2) AS premium_usd,
    ROUND(masterpiece, 2) AS masterpiece_usd,
    ROUND(premium + masterpiece, 2) AS limited_usd,
    ROUND(100.0 * (premium + masterpiece) / NULLIF(total, 0), 2) AS limited_share_pct
FROM monthly
ORDER BY month_start;
