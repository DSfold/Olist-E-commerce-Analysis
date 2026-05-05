-- 1_exploration.sql
-- first pass through Olist tables
-- goal: understand table sizes, keys, duplicates, nulls

-- what tables do I actually have?
SELECT table_name
FROM information_schema.tables
WHERE table_schema = 'public'
ORDER BY table_name;


-- quick row counts
SELECT 'orders' AS table_name, COUNT(*) AS rows FROM olist_orders
UNION ALL
SELECT 'order_items', COUNT(*) FROM olist_order_items
UNION ALL
SELECT 'customers', COUNT(*) FROM olist_customers
UNION ALL
SELECT 'payments', COUNT(*) FROM olist_order_payments
UNION ALL
SELECT 'reviews', COUNT(*) FROM olist_order_reviews
UNION ALL
SELECT 'products', COUNT(*) FROM olist_products;


-- look at the columns before joining anything
SELECT column_name, data_type
FROM information_schema.columns
WHERE table_name = 'olist_orders'
ORDER BY ordinal_position;

SELECT column_name, data_type
FROM information_schema.columns
WHERE table_name = 'olist_order_items'
ORDER BY ordinal_position;

SELECT column_name, data_type
FROM information_schema.columns
WHERE table_name = 'olist_order_payments'
ORDER BY ordinal_position;


-- sample rows
SELECT * FROM olist_orders LIMIT 10;
SELECT * FROM olist_order_items LIMIT 10;
SELECT * FROM olist_order_payments LIMIT 10;
SELECT * FROM olist_order_reviews LIMIT 10;


-- is order_id unique in orders?
SELECT
    COUNT(*) AS rows,
    COUNT(DISTINCT order_id) AS distinct_order_ids
FROM olist_orders;


-- how many item rows can one order have?
SELECT
    order_id,
    COUNT(*) AS item_rows
FROM olist_order_items
GROUP BY order_id
ORDER BY item_rows DESC
LIMIT 20;


-- how many payment rows can one order have?
SELECT
    order_id,
    COUNT(*) AS payment_rows
FROM olist_order_payments
GROUP BY order_id
ORDER BY payment_rows DESC
LIMIT 20;


-- order statuses
SELECT
    order_status,
    COUNT(*) AS orders
FROM olist_orders
GROUP BY order_status
ORDER BY orders DESC;


-- missing important dates
SELECT
    COUNT(*) FILTER (WHERE order_approved_at IS NULL) AS missing_approved_at,
    COUNT(*) FILTER (WHERE order_delivered_customer_date IS NULL) AS missing_delivered_date,
    COUNT(*) FILTER (WHERE order_estimated_delivery_date IS NULL) AS missing_estimated_delivery
FROM olist_orders;


