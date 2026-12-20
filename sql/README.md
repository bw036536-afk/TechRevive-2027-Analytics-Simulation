# TechRevive 2027 | SQL guide

[Project overview](../README.md) · [Database setup](../setup/README.md) · [Power BI report](../power-bi/techrevive-2027.pdf) · [Reconciliation queries](../validation/reconciliation.sql)

The 26 files in this folder are independent PostgreSQL analyses of the simulated year. Run each statement separately in pgAdmin to inspect its result. For the early scripts, use `SET DateStyle = 'ISO, MDY';` in the current session.

## Sales overview

These files preserve the original query logic, including the preliminary order checks. Only comments and whitespace have been organized for readability. Each query has a comment stating the question it answers.

| Analysis | Questions answered |
| --- | --- |
| [01 - Monthly revenue](01_monthly_revenue.sql) | How much revenue did TechRevive generate by month? |
| [02 - Monthly order volume](02_monthly_order_volume.sql) | How many orders did TechRevive receive each month? |
| [03 - Average order value](03_average_order_value.sql) | What is the average order value, both overall and excluding Premium and Masterpiece orders? |
| [04 - Month-over-month revenue growth](04_month_over_month_revenue_growth.sql) | Is revenue growing or declining from month to month, both overall and excluding Premium and Masterpiece orders? |
| [05 - Unusual sales months](05_unusual_sales_months.sql) | Which months have unusually high or low revenue, both overall and excluding Premium and Masterpiece orders? |

### Running and interpreting the queries

- Run these files in PostgreSQL after importing [orders_2027.csv](../data/source/orders_2027.csv) into `techrevive_2027.orders_2027`. Use a date type for `order_date`, a numeric type for `subtotal_usd`, and text for `order_id` and `primary_category`. These analysis files do not create or import tables.
- Run individual statements to view each result separately. Files 02, 03, and 04 begin with the original order-level inspection query.
- The original date strings use month/day/year format, so the PostgreSQL session must use MDY date interpretation. The average order value queries use the entire table without a date filter and assume it contains only the supplied 2027 orders.
- Revenue here means the sum of `subtotal_usd`. Average order value is the mean of those order subtotals. Currency formatting follows the PostgreSQL session locale. Taxes, shipping, fees, and costs are not included in these measures.
- The comparison queries exclude whole orders whose `primary_category` is `Premium` or `Masterpiece`. They do not remove individual line items from mixed orders.
- Monthly growth is displayed as an integer percentage. The first month has no previous-month comparison. The original formula assumes the previous month's revenue is nonzero, and months without orders do not appear.
- Unusually high or low months fall more than one population standard deviation above or below the mean of the monthly revenue values returned by the query. This is a descriptive rule for the simulated dataset, not proof of a real-world anomaly.

## Products and services

The second set of PostgreSQL analyses uses the item-level flat sales table. The original four-question file, `What sells the most.sql`, is split into four standalone files (09-12), so each business question has its own query block. Comments explain the source, filtering, grouping, counting, and sorting steps. The original calculations and filters are retained. File 12 only clarifies the output alias from `number_of_rows` to `number_of_orders`.

| Analysis | Questions answered |
| --- | --- |
| [06 - Revenue by product category](06_revenue_by_product_category.sql) | Which product categories generate the most revenue? |
| [07 - Orders by product category](07_orders_by_product_category.sql) | Which product categories have the highest number of distinct orders? |
| [08 - Revenue by controller platform](08_revenue_by_controller_platform.sql) | Which controller models and platforms generate the most revenue? |
| [09 - Upgrade type popularity](09_upgrade_type_popularity.sql) | Which individually selected upgrades appear in the most orders, considering repair add-ons and a la carte upgrades? |
| [10 - Repair tier popularity](10_repair_tier_popularity.sql) | Which repair tier appears in the most orders? |
| [11 - Bundle tier popularity](11_bundle_tier_popularity.sql) | Which bundle tier appears in the most orders? |
| [12 - Upgrade path popularity](12_upgrade_path_popularity.sql) | Which upgrade path appears in more orders, a la carte or bundles? |

### Running and interpreting the product and service queries

- Import [sales_2027_flat.csv](../data/source/sales_2027_flat.csv) into `techrevive_2027.sales_2027_flat` before running these files in PostgreSQL. Use a numeric type for `line_total_usd`, an integer type for `quantity`, and text for the IDs and category/option fields. These query files do not create or import tables.
- Each row represents an order item. Revenue is `SUM(line_total_usd)` in USD. Popularity is `COUNT(DISTINCT order_id)`, not units sold. Orders can appear in more than one category, upgrade group, tier, or path, so group-level order counts overlap.
- These queries use the entire supplied 2027 table without a date filter. Files 08 and 09 retain preliminary `SELECT *` inspection statements. Run each statement separately to view its result.
- Product comparisons group by `analysis_category`, including separate Premium, Refurbished, and Masterpiece groups. They also retain the other categories in the source rather than restricting the results to finished controllers.
- Platform analysis excludes `controller_model = 'Not applicable'`, then maps model prefixes to PlayStation, Xbox, or Nintendo. Other matching source rows fall under `N/A`. Revenue covers the included controller-related products and services.
- Upgrade-type popularity includes `Repair service` and `Individual upgrades` only. It excludes bundles, keeps Hall Effect and TMR separate, keeps the individual mouse-click package names, and combines Four Rear Inputs / Four Back Paddles. A single order can select multiple upgrade types. This measures selected packages, not the number of physical buttons or components installed.
- Repair-tier popularity includes only repair services. Bundle-tier popularity uses the three original variant titles OUTBREAK, APEX PREDATOR, and PATIENT ZERO. It assumes those names identify bundles in this dataset.
- Upgrade-path popularity compares `Individual upgrades` with `Upgrade bundle`. Repair-service add-ons are excluded. The clarified output alias in file 12 does not change the calculation.

## Customer purchase behavior

The three scripts preserve the original calculations and inspection queries. Run the statements individually in PostgreSQL using the same two tables as the earlier analyses. Use an integer for `customer_order_number`, a date for `order_date` and MDY date interpretation for script 14.

| Analysis | Method | Result in the simulated year |
| --- | --- | --- |
| [13. First and returning orders](13_first_vs_returning_orders.sql) | Group item rows by customer type after excluding Mail-In Kits. | 343 first orders and 157 subsequent orders. |
| [14. Days to second order](14_days_to_second_order.sql) | Use conditional aggregation to find the first two order dates for each customer, then subtract them. | 105 customers returned, averaging 71.70 days between purchases. |
| [15. First and second purchase categories](15_first_vs_second_purchase.sql) | Join each first order to the same customer's second order. Calculate percentages within each starting category with a window function. | Of 36 repeat customers who started with a repair, 13 chose another repair (36.11%). |

### Why the revenue totals differ

Script 13 counts the one remaining primary item per order in this dataset. Page 5 uses full order subtotals. The difference is the revenue from 103 Mail-In Kits.

| Purchase type | SQL 13 without kits | Mail-In Kits | Power BI with kits |
| --- | ---: | ---: | ---: |
| First | $55,477.74 | $1,299.35 | $56,777.09 |
| Returning | $23,599.10 | $759.62 | $24,358.72 |
| **Total** | **$79,076.84** | **$2,058.97** | **$81,135.81** |

The 157 returning orders came from 105 customers. The repeat rate counts each customer once. Someone whose first purchase was in December had less time to come back before year-end than someone who ordered in January.

## Website traffic and checkout

The website analysis covers Online Store sessions only. A visit can end without an order. A returning visitor has a prior observed visit, while a returning customer has a prior purchase. The SQL percentage columns run from 0 to 100. Power BI formats ratios as percentages.

| Analysis | Method | Result in the simulated year |
| --- | --- | --- |
| [16. Monthly traffic and conversion](16_monthly_website_performance.sql) | Count visitors within each month and divide converted sessions by total sessions. | July had the highest conversion rate (2.82%). December had the most visits (2,252). |
| [17. Device performance](17_device_performance.sql) | Compare each device’s share of sessions and conversion rate. | Mobile brought 64.55% of traffic. Desktop converted at 2.73% versus 2.01% on mobile. |
| [18. Traffic sources](18_traffic_source_performance.sql) | Join purchases to sessions by both IDs. Credit revenue to the referrer of the converting session. | Google brought 6,526 visits. Direct led sales at $30,839.49. Email led revenue per session at $6.31. |
| [19. Conversion funnel](19_conversion_funnel_analysis.sql) | Count sessions at each stage and use the preceding step as the drop-off denominator. | 16,990 sessions ended before a cart addition. Of 1,075 sessions reaching checkout, 653 ended without purchase. |
| [20. First and return visits](20_new_vs_returning_visitors.sql) | Use `ROW_NUMBER()` within visitor ID ordered by date and session ID. The ID breaks same-day ties because timestamps are unavailable. | 305 of 15,453 first visits converted (1.97%) versus 117 of 3,394 return visits (3.45%). |
| [21. Traffic and sales changes](21_traffic_and_sales_relationship.sql) | Aggregate orders and sessions by month separately, then use `LAG()` to compare consecutive months. | October and December had more traffic, fewer orders and lower sales. [Check 4](../validation/reconciliation.sql) separates core and release sales. |

## Channels and limited releases

| Analysis | Method | Result in the simulated year |
| --- | --- | --- |
| [22. Refurbished sales by channel](22_refurbished_by_channel.sql) | Restrict the comparison to refurbished controllers, the only category available on both channels. | eBay accounted for 78 of 98 orders and $5,559.22 of $6,899.02 in sales (80.58%). |
| [23. Sales by release schedule](23_release_month_comparison.sql) | Classify all 12 months using the release calendar and compare average monthly revenue. | Premium months averaged $9,632.61, Masterpiece months $5,983.64 and other months $2,843.23. |
| [24. Annual release mix](24_annual_release_mix.sql) | Calculate each segment’s share of orders and sales with window functions. | 92 Premium and Masterpiece orders accounted for 18.40% of orders and 51.61% of sales. |
| [25. Monthly release dependence](25_monthly_release_dependence.sql) | Sum release line items per order before joining to order subtotals. Group by purchase month. | September was the most dependent month. Premium orders contributed $7,500 of $10,313.50 (72.72%). |
| [26. Core business comparison](26_core_business_comparison.sql) | Exclude release orders and keep every calendar month. Divide total core sales by total core orders for each group’s average order value. | The eight release months averaged 36 core orders and $3,485.99 in core sales. The other four averaged 30 and $2,843.23. |

The simulation assumes that each release sells out. The eight release months and four other months also differ in timing. These comparisons describe the simulated sales mix and cannot isolate the effect of a launch on other purchases.
