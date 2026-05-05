-- 04_cohort_analysis.sql
-- customer cohorts / repeat purchase stuff
-- bit more advanced than basic KPIs


-- first purchase month for each customer
WITH customer_orders AS (
    SELECT
        c.customer_unique_id,
        o.order_id,
        date_trunc('month', o.purchase_ts)::date AS order_month
    FROM orders_clean o
    join customers_clean c
        ON o.customer_id = c.customer_id
    WHERE o.order_status = 'delivered'
),

first_purchase AS (
    select
        customer_unique_id,
        MIN(order_month) AS cohort_month
    FROM customer_orders
    GROUP BY customer_unique_id
)

SELECT
    f.cohort_month,
    c.order_month,
    (
        EXTRACT(year FROM age(c.order_month, f.cohort_month)) * 12
        + extract(month FROM age(c.order_month, f.cohort_month))
    )::int AS months_since_first_order,
    COUNT(DISTINCT c.customer_unique_id) as active_customers
FROM customer_orders c
JOIN first_purchase f
    on c.customer_unique_id = f.customer_unique_id
GROUP BY 1,2,3
ORDER BY 1,3;



-- cohort retention %
WITH customer_orders AS (
    SELECT
        c.customer_unique_id,
        date_trunc('month', o.purchase_ts)::date AS order_month
    FROM orders_clean o
    JOIN customers_clean c
        on o.customer_id = c.customer_id
    where o.order_status = 'delivered'
),

first_purchase AS (
    SELECT
        customer_unique_id,
        min(order_month) AS cohort_month
    FROM customer_orders
    GROUP BY customer_unique_id
),

cohort_activity AS (
    SELECT
        f.cohort_month,
        c.order_month,
        (
            EXTRACT(year FROM age(c.order_month, f.cohort_month)) * 12
            + EXTRACT(month FROM age(c.order_month, f.cohort_month))
        )::int AS month_number,
        COUNT(DISTINCT c.customer_unique_id) AS active_customers
    from customer_orders c
    JOIN first_purchase f
        ON c.customer_unique_id = f.customer_unique_id
    GROUP BY 1,2,3
),

cohort_size AS (
    select
        cohort_month,
        active_customers AS cohort_customers
    FROM cohort_activity
    WHERE month_number = 0
)

SELECT
    a.cohort_month,
    a.month_number,
    a.active_customers,
    s.cohort_customers,
    ROUND(a.active_customers::numeric / s.cohort_customers, 2) as retention_pct
FROM cohort_activity a
join cohort_size s
    ON a.cohort_month = s.cohort_month
ORDER BY a.cohort_month, a.month_number;



-- repeat vs one time customers
WITH customer_order_counts AS (
    SELECT
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS orders
    FROM orders_clean o
    JOIN customers_clean c
        on o.customer_id = c.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
)

select
    CASE
        WHEN orders = 1 THEN 'one_time'
        ELSE 'repeat'
    END AS customer_type,
    COUNT(*) as customers
FROM customer_order_counts
GROUP BY 1;



-- repeat purchase rate
WITH customer_order_counts AS (
    select
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS orders
    FROM orders_clean o
    join customers_clean c
        ON o.customer_id = c.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
)

SELECT
    COUNT(*) AS customers,
    COUNT(*) FILTER (WHERE orders > 1) as repeat_customers,
    ROUND(
        COUNT(*) FILTER (WHERE orders > 1)::numeric / COUNT(*) * 100,
        2
    ) AS repeat_customer_pct
from customer_order_counts;



-- avg orders and revenue per customer
WITH customer_metrics AS (
    SELECT
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id) as orders,
        SUM(p.total_payment) AS revenue
    FROM orders_clean o
    JOIN customers_clean c
        ON o.customer_id = c.customer_id
    join payments_clean p
        on o.order_id = p.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
)

SELECT
    ROUND(AVG(orders), 2) AS avg_orders_per_customer,
    round(AVG(revenue), 2) as avg_revenue_per_customer
FROM customer_metrics;