# TechRevive 2027 | Sales & Website Analytics

**In progress · PostgreSQL and Power BI · 500 simulated orders · 15 SQL scripts**

[**Open the five-page report (PDF)**](power-bi/techrevive-2027.pdf) · [Browse the SQL](sql/) · [Explore the dataset](data/source/README.md)

How often do customers come back for a second purchase, and what do they buy when they return? In this simulated year, **105 of 343 customers (30.61%)** placed at least two orders. Of those 105, **76 switched categories** on their second order. The matrix on page 5 shows which categories they moved between.

The orders and web traffic are fictional. The project uses catalog references from TechRevive, a controller repair, upgrade and refurbishment business. The results describe a practice scenario and do not predict sales.

[![Customer Purchase Behavior in Power BI showing repeat customers, purchase frequency, days to a second order and changes in purchase category](images/05-customer-purchase-behavior.png)](power-bi/techrevive-2027.pdf)

## Power BI report

I started with monthly sales and order volume, then used individual order lines to explore product choices. For the customer page I grouped orders by customer and paired each first purchase with the next one. I kept the earlier page layouts so the report shows how my analysis and design developed.

| Page preview | Business question | SQL scripts |
| --- | --- | --- |
| [1. Overall Business Performance](images/01-overall-business-performance.png) | How much did limited releases change average order value? | 01–05 |
| [2. Product & Platform Performance](images/02-product-and-platform.png) | Which categories and platforms generated the most sales? | 06–08 |
| [3. Repairs & Individual Upgrades](images/03-repairs-and-upgrades.png) | Which repair tiers and upgrades did customers choose? | 09–10 |
| [4. Bundles & Upgrade Paths](images/04-bundles-and-upgrade-paths.png) | How did à la carte orders compare with bundles? | 11–12 |
| [5. Customer Purchase Behavior](images/05-customer-purchase-behavior.png) | How long did customers take to return, and did they change categories? | 13–15 |

The PDF is a static export. The platform chart on page 2 covers **$79,076.84** in controller-related sales. On page 5 the orange slice represents **15 customers (4.4%)** who ordered four or more times. These labels are partly or fully hidden in the export.

[Original one-page report](power-bi/overall-business-performance.pdf) · [Original overview image](images/overall-business-performance.png) · [Power BI theme](power-bi/TechRevive_Analytics_Theme.json)

**Core business** excludes whole orders whose `primary_category` is `Premium` or `Masterpiece`. Average order value was $162.27 across all 500 orders and $96.23 for the remaining 408 core orders. Sales exclude taxes, shipping, fees and costs.

## Data and transparency

All orders, customer identifiers, and website activity in this dataset are fictional. The dataset was generated with AI assistance for practice. Its documentation records real TechRevive catalog titles, prices, SKUs, and product identifiers checked on September 25, 2026. Premium and Masterpiece releases are hypothetical.

The 2027 dates describe a practice scenario. This project is not a forecast or a report of actual business results. Some patterns were deliberately built into the simulation; finding those patterns does not establish real customer behavior.

The supplied version 2 dataset contains:

| Source file | What one row represents |
| --- | --- |
| `orders_2027.csv` | One order |
| `order_items_2027.csv` | One item within an order |
| `sales_2027_flat.csv` | One item with its order and catalog details |
| `products.csv` | One catalog reference or hypothetical release |
| `releases_2027.csv` | One hypothetical limited release |
| `website_sessions_2027.csv` | One simulated website visit |
| `website_traffic_daily_2027.csv` | One day of website activity |

See the [dataset documentation](data/source/README.md), [data dictionary](data/source/data_dictionary.csv), and [report definitions](data/source/REPORT_GUIDE.md) for source assumptions and column meanings.

## SQL analysis: sales overview

The first set of completed PostgreSQL queries is organized below. These files preserve the original query logic, including the preliminary order checks; only comments and whitespace have been organized for readability. Each query has a comment stating the question it answers.

| Analysis | Questions answered |
| --- | --- |
| [01 - Monthly revenue](sql/01_monthly_revenue.sql) | How much revenue did TechRevive generate by month? |
| [02 - Monthly order volume](sql/02_monthly_order_volume.sql) | How many orders did TechRevive receive each month? |
| [03 - Average order value](sql/03_average_order_value.sql) | What is the average order value, both overall and excluding Premium and Masterpiece orders? |
| [04 - Month-over-month revenue growth](sql/04_month_over_month_revenue_growth.sql) | Is revenue growing or declining from month to month, both overall and excluding Premium and Masterpiece orders? |
| [05 - Unusual sales months](sql/05_unusual_sales_months.sql) | Which months have unusually high or low revenue, both overall and excluding Premium and Masterpiece orders? |

### Running and interpreting the queries

- Run these files in PostgreSQL after importing [orders_2027.csv](data/source/orders_2027.csv) into `techrevive_2027.orders_2027`. Use a date type for `order_date`, a numeric type for `subtotal_usd`, and text for `order_id` and `primary_category`. These analysis files do not create or import tables.
- Run individual statements to view each result separately. Files 02, 03, and 04 begin with the original order-level inspection query.
- The original date strings use month/day/year format, so the PostgreSQL session must use MDY date interpretation. The average order value queries use the entire table without a date filter and assume it contains only the supplied 2027 orders.
- Revenue here means the sum of `subtotal_usd`; average order value is the mean of those order subtotals. Currency formatting follows the PostgreSQL session locale. Taxes, shipping, fees, and costs are not included in these measures.
- The comparison queries exclude whole orders whose `primary_category` is `Premium` or `Masterpiece`; they do not remove individual line items from mixed orders.
- Monthly growth is displayed as an integer percentage. The first month has no previous-month comparison. The original formula assumes the previous month's revenue is nonzero, and months without orders do not appear.
- Unusually high or low months fall more than one population standard deviation above or below the mean of the monthly revenue values returned by the query. This is a descriptive rule for the simulated dataset, not proof of a real-world anomaly.

## SQL analysis: product and service performance

The second set of PostgreSQL analyses uses the item-level flat sales table. The original four-question file, `What sells the most.sql`, is split into four standalone files (09-12), so each business question has its own query block. Comments explain the source, filtering, grouping, counting, and sorting steps. The original calculations and filters are retained; file 12 only clarifies the output alias from `number_of_rows` to `number_of_orders`.

| Analysis | Questions answered |
| --- | --- |
| [06 - Revenue by product category](sql/06_revenue_by_product_category.sql) | Which product categories generate the most revenue? |
| [07 - Orders by product category](sql/07_orders_by_product_category.sql) | Which product categories have the highest number of distinct orders? |
| [08 - Revenue by controller platform](sql/08_revenue_by_controller_platform.sql) | Which controller models and platforms generate the most revenue? |
| [09 - Upgrade type popularity](sql/09_upgrade_type_popularity.sql) | Which individually selected upgrades appear in the most orders, considering repair add-ons and a la carte upgrades? |
| [10 - Repair tier popularity](sql/10_repair_tier_popularity.sql) | Which repair tier appears in the most orders? |
| [11 - Bundle tier popularity](sql/11_bundle_tier_popularity.sql) | Which bundle tier appears in the most orders? |
| [12 - Upgrade path popularity](sql/12_upgrade_path_popularity.sql) | Which upgrade path appears in more orders: a la carte or bundles? |

### Running and interpreting the product and service queries

- Import [sales_2027_flat.csv](data/source/sales_2027_flat.csv) into `techrevive_2027.sales_2027_flat` before running these files in PostgreSQL. Use a numeric type for `line_total_usd`, an integer type for `quantity`, and text for the IDs and category/option fields. These query files do not create or import tables.
- Each row represents an order item. Revenue is `SUM(line_total_usd)` in USD; popularity is `COUNT(DISTINCT order_id)`, not units sold. Orders can appear in more than one category, upgrade group, tier, or path, so group-level order counts are not additive.
- These queries use the entire supplied 2027 table without a date filter. Files 08 and 09 retain preliminary `SELECT *` inspection statements; run each statement separately to view its result.
- Product comparisons group by `analysis_category`, including separate Premium, Refurbished, and Masterpiece groups. They also retain the other categories in the source rather than restricting the results to finished controllers.
- Platform analysis excludes `controller_model = 'Not applicable'`, then maps model prefixes to PlayStation, Xbox, or Nintendo. Other matching source rows fall under `N/A`. Revenue covers the included controller-related products and services.
- Upgrade-type popularity includes `Repair service` and `Individual upgrades` only. It excludes bundles, keeps Hall Effect and TMR separate, keeps the individual mouse-click package names, and combines Four Rear Inputs / Four Back Paddles. A single order can select multiple upgrade types. This measures selected packages, not the number of physical buttons or components installed.
- Repair-tier popularity includes only repair services. Bundle-tier popularity uses the three original variant-title values: OUTBREAK, APEX PREDATOR, and PATIENT ZERO. It assumes those names identify bundles in this dataset.
- Upgrade-path popularity compares `Individual upgrades` with `Upgrade bundle`; repair-service add-ons are excluded. The clarified output alias in file 12 does not change the calculation.

## SQL analysis of customer purchase behavior

The three scripts preserve the original calculations and inspection queries. Run the statements individually in PostgreSQL using the same two tables as the earlier analyses. Use an integer for `customer_order_number`, a date for `order_date` and MDY date interpretation for script 14.

| Analysis | Method | Result in the simulated year |
| --- | --- | --- |
| [13. First and returning orders](sql/13_first_vs_returning_orders.sql) | Group item rows by customer type after excluding Mail-In Kits. | 343 first orders and 157 subsequent orders. |
| [14. Days to second order](sql/14_days_to_second_order.sql) | Use conditional aggregation to find the first two order dates for each customer, then subtract them. | 105 customers returned, averaging 71.70 days between purchases. |
| [15. First and second purchase categories](sql/15_first_vs_second_purchase.sql) | Join each first order to the same customer's second order. Calculate percentages within each starting category with a window function. | Of 36 repeat customers who started with a repair, 13 chose another repair (36.11%). |

### Why the revenue totals differ

Script 13 counts the one remaining primary item per order in this dataset. Page 5 uses full order subtotals. The difference is the revenue from 103 Mail-In Kits.

| Purchase type | SQL 13 without kits | Mail-In Kits | Power BI with kits |
| --- | ---: | ---: | ---: |
| First | $55,477.74 | $1,299.35 | $56,777.09 |
| Returning | $23,599.10 | $759.62 | $24,358.72 |
| **Total** | **$79,076.84** | **$2,058.97** | **$81,135.81** |

The 157 returning orders came from 105 customers. The repeat rate counts each customer once. Someone whose first purchase was in December had less time to come back before year-end than someone who ordered in January.

## Current progress

- Five Power BI pages and 15 SQL scripts cover sales, product mix, service choices and customer behavior.
- The repository includes the report exports and theme. The editable Power BI model stays local.
- Website traffic and conversion are next, followed by a closer look at sales channels and limited releases.

## Repository layout

```text
data/source/       Supplied version 2 data, documentation, and example reports
sql/               SQL queries as they are completed
power-bi/          Power BI report exports and theme
images/            Report preview images
```

The CSV reports in `data/source/reports/` were supplied with the generated dataset as reference outputs. They are not presented as independently completed portfolio analysis. The included source `VALIDATION.md` records the dataset preparation checks, not validation of the developing Power BI report.

## Measurement rules

- Count distinct order IDs when using the flat sales file: an order can have several item rows.
- Use item amounts for item-level sales. Do not sum repeated order totals across item rows.
- Calculate website conversion as converted sessions divided by total sessions. Exclude eBay orders from website conversion.
- For a month or year, divide the summed converted-session count by the summed session count rather than averaging daily conversion rates.
- Inspect blank values before removing records. Some missing SKU, device, and referrer values are intentional.
- Keep traffic and sales at appropriate levels of detail so joins do not duplicate visits or sales.

Costs, marketplace fees, taxes, and shipping are not modeled. The dataset supports sales analysis; it does not support a complete profit calculation.

## Working with the files

Download or clone this repository and read the [dataset documentation](data/source/README.md) first. The flat sales CSV provides an accessible starting point for sales analysis. Website traffic is stored separately for conversion analysis. The detailed orders, items, and products files support relational modeling.

Additional queries, report pages, and instructions for reproducing the analysis will be added as the project develops.

