-- Run once in an empty PostgreSQL database. The script stops if this schema already exists.

BEGIN;

CREATE SCHEMA techrevive_2027;

CREATE TABLE techrevive_2027.orders_2027 (
    order_id text PRIMARY KEY,
    order_date date,
    customer_id text,
    customer_order_number integer,
    customer_type text,
    primary_category text,
    mail_in_method text,
    order_status text,
    item_count integer,
    subtotal_usd numeric(12,2),
    currency text,
    is_synthetic boolean,
    sales_channel text,
    session_id text,
    device_type text,
    referrer_source text,
    referrer_name text,
    channel_assignment_basis text
);

CREATE TABLE techrevive_2027.order_items_2027 (
    order_item_id text PRIMARY KEY,
    order_id text,
    catalog_entry_id text,
    product_id text,
    variant_id text,
    sku text,
    product_title text,
    variant_title text,
    controller_model text,
    quantity int,
    unit_price_usd numeric(12,2),
    line_total_usd numeric(12,2),
    release_id text,
    edition_number integer,
    simulated_unit_id text,
    is_synthetic boolean
);

CREATE TABLE techrevive_2027.sales_2027_flat (
    order_item_id text PRIMARY KEY,
    order_id text,
    order_date date,
    sales_channel text,
    customer_id text,
    customer_type text,
    catalog_entry_id text,
    product_id text,
    variant_id text,
    sku text,
    sku_status text,
    product_title text,
    variant_title text,
    analysis_category text,
    analysis_product_type text,
    repair_tier text,
    joystick_upgrade text,
    mouse_click_upgrade text,
    rear_input_upgrade text,
    controller_model text,
    quantity int,
    unit_price_usd numeric(12,2),
    line_total_usd numeric(12,2),
    currency text,
    mail_in_method text,
    session_id text,
    device_type text,
    referrer_source text,
    referrer_name text,
    release_id text,
    edition_number integer,
    simulated_unit_id text,
    price_basis text,
    is_synthetic boolean
);

CREATE TABLE techrevive_2027.website_sessions_2027 (
    session_id text PRIMARY KEY,
    date date,
    visitor_id text,
    sales_channel text,
    device_type text,
    referrer_source text,
    referrer_name text,
    pageviews integer,
    added_to_cart boolean,
    reached_checkout boolean,
    completed_checkout boolean,
    order_id text,
    is_synthetic boolean
);

CREATE TABLE techrevive_2027.releases_2027 (
    release_id text PRIMARY KEY,
    catalog_entry_id text,
    category text,
    release_date date,
    selling_window_end date,
    quantity_available int,
    unit_price_usd numeric(12,2),
    price_basis text,
    is_synthetic boolean,
    quantity_sold int,
    quantity_remaining int
);

COMMIT;
