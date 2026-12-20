# Reproduce the analysis in PostgreSQL

[Project overview](../README.md) · [SQL guide](../sql/README.md) · [Source data](../data/source/README.md)

Download or clone this repository. Use an empty database where you can create a schema. PostgreSQL 18 was used for the checks. The [table definitions](tables.sql) create the `techrevive_2027` schema and five input tables. Setup stops if the schema already exists. If you already loaded the same dataset, skip the import and run the checks below.

## Option 1 · psql

From the repository root, substitute your database name for `my_database` and run these commands in your terminal.

```sh
psql -X -v ON_ERROR_STOP=1 -d my_database -f setup/tables.sql
psql -X -v ON_ERROR_STOP=1 -d my_database -f setup/load.psql
psql -X -v ON_ERROR_STOP=1 -d my_database -f validation/reconciliation.sql
```

The [loader](load.psql) uses client-side `\copy` with paths relative to the repository root. The five imports share a transaction. If an import fails, fix the file path or input problem and rerun the loader after the failed session exits.

## Option 2 · pgAdmin

1. Open the Query Tool for the empty database and execute [tables.sql](tables.sql).
2. Refresh the schema list. For each table below, use **Import/Export Data** to import the matching CSV from `data/source/`. Choose CSV, UTF-8, comma delimiter and header enabled. Keep all columns in the original order.
3. Run each statement in [reconciliation.sql](../validation/reconciliation.sql) separately to see all five results.

| Table | CSV | Rows | One row represents |
| --- | --- | ---: | --- |
| orders_2027 | [orders_2027.csv](../data/source/orders_2027.csv) | 500 | An order |
| order_items_2027 | [order_items_2027.csv](../data/source/order_items_2027.csv) | 603 | An item on an order |
| sales_2027_flat | [sales_2027_flat.csv](../data/source/sales_2027_flat.csv) | 603 | An item with its order and catalog details |
| website_sessions_2027 | [website_sessions_2027.csv](../data/source/website_sessions_2027.csv) | 18,847 | A visit to the online store |
| releases_2027 | [releases_2027.csv](../data/source/releases_2027.csv) | 8 | A scheduled limited release |

## Check the results

| Statement | Expected result |
| --- | --- |
| 1. Order totals | Both sales totals equal $81,135.81 with zero exceptions. |
| 2. Mail-In Kits | $1,299.35 on first orders and $759.62 on returning orders. Both differences are zero. |
| 3. Checkout matches | 422 matched pairs and zero exceptions. |
| 4. Web sales | October and December. Core web sales grew 67.67% and 46.86% respectively. |
| 5. Monthly core sales | $3,485.99 in release months and $2,843.23 in other months. |

Run any [numbered SQL file](../sql/README.md) in the loaded database. Several early queries use month-first date strings. Run `SET DateStyle = 'ISO, MDY';` in the same session before using them. Some files include an initial inspection query. The final results appear in subsequent statements. Power BI is optional for reproducing the SQL results.
