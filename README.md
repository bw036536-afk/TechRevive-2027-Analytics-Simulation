# TechRevive 2027 | Sales & Website Analytics

**PostgreSQL · Power BI · 26 business questions · 500 simulated orders · 18,847 website sessions**

[**View the eight-page report (PDF)**](power-bi/techrevive-2027.pdf) · [SQL guide and findings](sql/README.md) · [Reproduce the analysis](setup/README.md) · [Source data](data/source/README.md)

TechRevive repairs, upgrades and refurbishes gaming controllers. I used a simulated year of orders and website visits to investigate how product releases, repeat purchases and traffic sources shaped sales.

## Why did sales fall when traffic rose?

In October and December, website visits increased while orders and revenue fell. I separated Premium and Masterpiece sales from the rest of the online store. **Core web revenue grew in both months.** The decline in limited-release sales more than offset that growth.

| Month vs. previous month | Visits | Website revenue | Limited-release revenue change | Core web revenue change |
| --- | ---: | ---: | ---: | ---: |
| October | +13.55% | −65.21% | −$7,500.00 | +$1,328.78 (+67.67%) |
| December | +15.02% | −27.40% | −$4,375.00 | +$1,658.65 (+46.86%) |

[Query 21](sql/21_traffic_and_sales_relationship.sql) identifies these months. [Reconciliation query 4](validation/reconciliation.sql) breaks the change into core and limited-release sales, excluding eBay from both. I would track these sales separately before using a monthly revenue decline to judge a traffic source.

[![Website Traffic and Conversion showing monthly sessions, orders, device performance and the October and December declines](images/06-website-traffic-and-conversion.png)](power-bi/techrevive-2027.pdf)

## What else stood out?

- **Sales concentration.** Premium and Masterpiece orders generated $41,875 of $81,135.81 in sales (51.61%) from 92 of 500 orders (18.40%). Average order value was $162.27 overall and $96.23 for the 408 core orders.
- **Repeat purchases.** Of 343 customers, 105 (30.61%) placed a second order during the year. Of those 105, [76 switched categories](images/05-customer-purchase-behavior.png). Customers who first ordered late in the year had less time to return.
- **Checkout.** Of 1,075 sessions that reached checkout, 422 completed a purchase. I would investigate those 653 incomplete sessions by device before deciding what to change. The data cannot tell us why visitors left.

## Power BI report

| Page preview | Business question | SQL scripts |
| --- | --- | --- |
| [1. Overall Business Performance](images/01-overall-business-performance.png) | How did average order value compare with and without limited releases? | 01–05 |
| [2. Product & Platform Performance](images/02-product-and-platform.png) | Which categories and platforms generated the most sales? | 06–08 |
| [3. Repairs & Individual Upgrades](images/03-repairs-and-upgrades.png) | Which repair tiers and upgrades did customers choose? | 09–10 |
| [4. Bundles & Upgrade Paths](images/04-bundles-and-upgrade-paths.png) | How did à la carte orders compare with bundles? | 11–12 |
| [5. Customer Purchase Behavior](images/05-customer-purchase-behavior.png) | How long did customers take to return, and did they change categories? | 13–15 |
| [6. Website Traffic & Conversion](images/06-website-traffic-and-conversion.png) | Which devices converted most often, and when did sales diverge from traffic? | 16, 17, 21 |
| [7. Traffic Sources & Checkout](images/07-traffic-sources-and-checkout.png) | Which referrers generated sales, and where did visitors leave? | 18–20 |
| [8. Sales Channels & Limited Releases](images/08-sales-channels-and-limited-releases.png) | How did refurbished sales vary by channel and core sales by release schedule? | 22–26 |

The PDF is a static export. Two labels are hard to read at export size. The platform chart on page 2 covers **$79,076.84** in controller-related sales, excluding Mail-In Kits. The orange slice on page 5 represents **15 customers (4.4%)** with four or more orders. The [SQL guide](sql/README.md#why-the-revenue-totals-differ) reconciles the $2,058.97 in kits included on page 5 and excluded from query 13.

[Original one-page report](power-bi/overall-business-performance.pdf) · [Original overview image](images/overall-business-performance.png) · [Power BI theme](power-bi/TechRevive_Analytics_Theme.json)

## Data and methods

I used order subtotals to measure sales, individual line items to compare products, and sessions to calculate conversion. I matched each completed website session to an online order and kept 78 eBay orders outside website metrics. The [five checks](validation/reconciliation.sql) reconcile order totals, kit revenue, session matches, web sales changes and core sales per month.

The orders, customer IDs and website activity are fictional. The dataset was generated with AI assistance using TechRevive catalog references checked on September 25, 2026. The Premium and Masterpiece releases are hypothetical and assume sellouts. The results describe a practice scenario. They cannot establish causal effects or predict actual business performance. Sales exclude taxes, shipping, fees and costs.

[Dataset documentation](data/source/README.md) · [Data dictionary](data/source/data_dictionary.csv) · [Reference report definitions](data/source/REPORT_GUIDE.md)

The supplied CSV reports in `data/source/reports/` provide reference totals for checking the analysis. The editable Power BI model stays local.
