-- TechRevive 2027 | Portfolio review | PostgreSQL
-- Each SELECT is independent and read-only. Highlight one complete statement in pgAdmin.
-- The checks apply to the unfiltered 2027 simulation. All sales amounts are USD.
-- Required schema: techrevive_2027. Money columns are numeric.

-- 1. Pages 1 and 2. Expect 500 orders, 603 lines, $81,135.81 on each side and zero exceptions.
WITH items AS (
    SELECT order_id, COUNT(*) AS lines, SUM(line_total_usd) AS line_sales
    FROM techrevive_2027.order_items_2027
    GROUP BY order_id
)
SELECT COUNT(o.order_id) AS orders, COUNT(DISTINCT o.order_id) AS unique_orders,
       SUM(i.lines) AS item_lines, SUM(o.subtotal_usd) AS order_sales,
       SUM(i.line_sales) AS item_sales,
       COUNT(*) FILTER (WHERE o.order_id IS NULL OR i.order_id IS NULL
                         OR o.subtotal_usd IS DISTINCT FROM i.line_sales) AS exceptions
FROM techrevive_2027.orders_2027 AS o
FULL JOIN items AS i USING (order_id);

-- 2. Q13 to Page 5. Add kit revenue to the SQL result to match full order revenue.
-- Use one row per order before joining. Both differences should equal zero.
WITH lines AS (
    SELECT order_id,
           SUM(CASE WHEN analysis_category = 'Mail-In Kit' THEN 0 ELSE line_total_usd END) AS non_kit,
           SUM(CASE WHEN analysis_category = 'Mail-In Kit' THEN line_total_usd ELSE 0 END) AS kits
    FROM techrevive_2027.sales_2027_flat
    GROUP BY order_id
)
SELECT o.customer_type, COUNT(*) AS orders, SUM(l.non_kit) AS q13_usd,
       SUM(l.kits) AS kits_usd, SUM(o.subtotal_usd) AS page_5_usd,
       SUM(o.subtotal_usd - l.non_kit - l.kits) AS difference_usd
FROM techrevive_2027.orders_2027 AS o
JOIN lines AS l USING (order_id)
GROUP BY o.customer_type
ORDER BY o.customer_type;

-- 3. Pages 6 and 7. Match each completed session to exactly one store order in both directions.
-- Expect 422 matched pairs and zero exceptions. eBay sales fall outside this check.
WITH sessions AS (
    SELECT session_id, order_id, COUNT(*) AS n
    FROM techrevive_2027.website_sessions_2027
    WHERE completed_checkout IS TRUE
    GROUP BY session_id, order_id
), store AS (
    SELECT session_id, order_id, COUNT(*) AS n
    FROM techrevive_2027.orders_2027
    WHERE sales_channel = 'Online Store'
    GROUP BY session_id, order_id
)
SELECT COUNT(*) FILTER (WHERE s.n = 1 AND o.n = 1) AS matched_pairs,
       COUNT(*) FILTER (WHERE s.n IS DISTINCT FROM 1 OR o.n IS DISTINCT FROM 1) AS exceptions
FROM sessions AS s FULL JOIN store AS o USING (session_id, order_id);

-- 4. Pages 6 and 8. For months with rising visits and falling sales, isolate the release mix.
-- Apply the online-only filter to both sales series. Growth is a percentage, not a fraction.
WITH traffic AS (
    SELECT DATE_TRUNC('month', date)::date AS month_start, COUNT(*) AS visits
    FROM techrevive_2027.website_sessions_2027
    GROUP BY 1
), sales AS (
    SELECT DATE_TRUNC('month', order_date)::date AS month_start,
           SUM(subtotal_usd) AS revenue,
           SUM(CASE WHEN primary_category IN ('Premium', 'Masterpiece')
                    THEN subtotal_usd ELSE 0 END) AS limited
    FROM techrevive_2027.orders_2027
    WHERE sales_channel = 'Online Store'
    GROUP BY 1
), changes AS (
    SELECT month_start, visits, revenue, limited, revenue - limited AS core,
           LAG(visits) OVER w AS prior_visits, LAG(revenue) OVER w AS prior_revenue,
           LAG(limited) OVER w AS prior_limited, LAG(revenue - limited) OVER w AS prior_core
    FROM traffic JOIN sales USING (month_start)
    WINDOW w AS (ORDER BY month_start)
)
SELECT month_start, ROUND(100.0 * (visits - prior_visits) / NULLIF(prior_visits, 0), 2) AS visits_pct,
       ROUND(100.0 * (revenue - prior_revenue) / NULLIF(prior_revenue, 0), 2) AS web_sales_pct,
       limited - prior_limited AS limited_change_usd, core - prior_core AS core_change_usd,
       revenue - prior_revenue AS web_change_usd, prior_core, core,
       ROUND(100.0 * (core - prior_core) / NULLIF(prior_core, 0), 2) AS core_growth_pct
FROM changes
WHERE visits > prior_visits AND revenue < prior_revenue
ORDER BY month_start;

-- 5. Page 8. Group all twelve calendar months first so a zero-order month stays in the denominator.
WITH months AS (
    SELECT m::date AS start_date,
           CASE WHEN EXISTS (
               SELECT 1 FROM techrevive_2027.releases_2027 AS r
               WHERE r.release_date >= m AND r.release_date < m + INTERVAL '1 month'
           ) THEN 'Release' ELSE 'No release' END AS month_type
    FROM generate_series(TIMESTAMP '2027-01-01', TIMESTAMP '2027-12-01', INTERVAL '1 month') AS t(m)
), totals AS (
    SELECT m.start_date, m.month_type, COUNT(o.order_id) AS orders,
           COALESCE(SUM(o.subtotal_usd), 0) AS revenue
    FROM months AS m LEFT JOIN techrevive_2027.orders_2027 AS o
      ON o.order_date >= m.start_date AND o.order_date < m.start_date + INTERVAL '1 month'
     AND o.primary_category NOT IN ('Premium', 'Masterpiece')
    GROUP BY m.start_date, m.month_type
)
SELECT month_type, COUNT(*) AS months, ROUND(AVG(orders), 2) AS core_orders_per_month,
       ROUND(AVG(revenue), 2) AS core_sales_per_month,
       ROUND(SUM(revenue) / NULLIF(SUM(orders), 0), 2) AS core_aov
FROM totals GROUP BY month_type ORDER BY months DESC;
