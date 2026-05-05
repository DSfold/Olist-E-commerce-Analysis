-- 2_cleaning.sql
-- basic clean for Olist
-- keeping raw tables untouched

DROP VIEW IF EXISTS orders_clean;
CREATE VIEW orders_clean AS
SELECT
    order_id,
    customer_id,
    order_status,
    order_purchase_timestamp AS purchase_ts,
    order_approved_at AS approved_ts,
    order_delivered_customer_date AS delivered_ts,
    order_estimated_delivery_date AS estimated_delivery_ts
FROM olist_orders;


DROP VIEW IF EXISTS order_items_clean;
CREATE VIEW order_items_clean AS
SELECT
    order_id,
    order_item_id,
    product_id,
    seller_id,
    price,
    freight_value
FROM olist_order_items;


-- one order can have multiple payment rows
-- so I want one row per order here
DROP VIEW IF EXISTS payments_clean;
CREATE VIEW payments_clean AS
SELECT
    order_id,
    SUM(payment_value) AS total_payment,
    COUNT(*) AS payment_rows,
    MAX(payment_installments) AS max_installments
FROM olist_order_payments
GROUP BY order_id;


DROP VIEW IF EXISTS reviews_clean;
CREATE VIEW reviews_clean AS
SELECT
    review_id,
    order_id,
    review_score,
    review_creation_date AS review_created_ts,
    review_answer_timestamp AS review_answer_ts
FROM olist_order_reviews;


DROP VIEW IF EXISTS customers_clean;
CREATE VIEW customers_clean AS
SELECT
    customer_id,
    customer_unique_id,
    customer_city,
    customer_state
FROM olist_customers;


DROP VIEW IF EXISTS products_clean;
CREATE VIEW products_clean AS
SELECT
    product_id,
    product_category_name
FROM olist_products;

-- quick check after creating views
SELECT COUNT(*) FROM orders_clean;
SELECT COUNT(*) FROM payments_clean;
SELECT COUNT(*) FROM order_items_clean;