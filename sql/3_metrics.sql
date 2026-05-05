-- 3_metrics.sql
-- first business metrics for olist
-- using clean views from 2nd file


-- total orders and revenue
select
    COUNT(distinct o.order_id) as orders,
    sum(p.total_payment) as revenue
FROM orders_clean o
JOIN payments_clean p
    ON o.order_id = p.order_id
where o.order_status = 'delivered';


-- monthly revenue / orders / avg order value
SELECT
    date_trunc('month', o.purchase_ts)::date AS month,
    count(DISTINCT o.order_id) as orders,
    SUM(p.total_payment) as revenue,
    sum(p.total_payment) / COUNT(DISTINCT o.order_id) AS avg_order_value
from orders_clean o
join payments_clean p
    on o.order_id = p.order_id
WHERE o.order_status = 'delivered'
group by 1
ORDER BY 1;


-- revenue by state
select
    c.customer_state,
    COUNT(DISTINCT o.order_id) AS orders,
    sum(p.total_payment) as revenue
FROM orders_clean o
JOIN payments_clean p
    ON o.order_id = p.order_id
join customers_clean c
    on o.customer_id = c.customer_id
WHERE o.order_status = 'delivered'
GROUP BY c.customer_state
order by revenue desc;


-- review score distribution
SELECT
    r.review_score,
    COUNT(*) as reviews
from reviews_clean r
JOIN orders_clean o
    ON r.order_id = o.order_id
where o.order_status = 'delivered'
GROUP BY r.review_score
order by r.review_score;


-- delivery performance
select
    COUNT(*) as delivered_orders,
    COUNT(*) FILTER (WHERE delivered_ts <= estimated_delivery_ts) AS on_time_orders,
    COUNT(*) filter (where delivered_ts > estimated_delivery_ts) as late_orders,
    ROUND(
        COUNT(*) FILTER (WHERE delivered_ts <= estimated_delivery_ts)::numeric
        / COUNT(*),
        2
    ) AS on_time_pct
FROM orders_clean
where order_status = 'delivered'
  AND delivered_ts is not null
  AND estimated_delivery_ts IS NOT NULL;


-- avg delivery days by review score
SELECT
    r.review_score,
    COUNT(*) as orders,
    round(avg(EXTRACT(day FROM o.delivered_ts - o.purchase_ts)), 2) as avg_delivery_days
FROM orders_clean o
JOIN reviews_clean r
    ON o.order_id = r.order_id
WHERE o.order_status = 'delivered'
  and o.delivered_ts IS NOT NULL
GROUP BY r.review_score
ORDER BY r.review_score;


-- product categories by revenue
SELECT
    pr.product_category_name,
    COUNT(distinct o.order_id) AS orders,
    SUM(i.price + i.freight_value) as item_revenue
FROM orders_clean o
JOIN order_items_clean i
    on o.order_id = i.order_id
JOIN products_clean pr
    ON i.product_id = pr.product_id
WHERE o.order_status = 'delivered'
GROUP BY pr.product_category_name
ORDER BY item_revenue desc
LIMIT 20;


-- sellers by revenue
select
    i.seller_id,
    COUNT(DISTINCT o.order_id) AS orders,
    SUM(i.price + i.freight_value) AS revenue
FROM orders_clean o
JOIN order_items_clean i
    ON o.order_id = i.order_id
WHERE o.order_status = 'delivered'
GROUP BY i.seller_id
ORDER BY revenue DESC
LIMIT 20;