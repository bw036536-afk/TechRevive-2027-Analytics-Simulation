-- 19. Between which two steps did the most sessions drop out?
-- The simulated funnel is sequential. Every checkout began with a cart addition.

WITH totals AS (
    SELECT
        COUNT(*) AS visits,
        COUNT(*) FILTER (WHERE added_to_cart) AS carts,
        COUNT(*) FILTER (WHERE reached_checkout) AS checkouts,
        COUNT(*) FILTER (WHERE completed_checkout) AS purchases
    FROM techrevive_2027.website_sessions_2027
    WHERE sales_channel = 'Online Store'
      AND date >= DATE '2027-01-01'
      AND date <  DATE '2028-01-01'
),
-- Turn the four counts into four ordered rows for a funnel visual.
stages AS (
    SELECT 1 AS step, 'Visited website' AS stage, visits AS sessions FROM totals
    UNION ALL
    SELECT 2, 'Added to cart', carts FROM totals
    UNION ALL
    SELECT 3, 'Reached checkout', checkouts FROM totals
    UNION ALL
    SELECT 4, 'Completed purchase', purchases FROM totals
),
comparison AS (
    SELECT
        step, stage, sessions,
        FIRST_VALUE(sessions) OVER (ORDER BY step) AS initial_sessions,
        LAG(sessions) OVER (ORDER BY step) AS prior_sessions
    FROM stages
)
-- Losses are shown on the destination row. Step 1 has no prior stage.
SELECT
    step, stage, sessions,
    ROUND(100.0 * sessions / NULLIF(initial_sessions, 0), 4) AS share_of_visits_pct,
    prior_sessions - sessions AS sessions_lost,
    ROUND(
        100.0 * (prior_sessions - sessions) / NULLIF(prior_sessions, 0),
        4
    ) AS drop_off_pct
FROM comparison
ORDER BY step;
