CREATE OR REPLACE TABLE gold.dim_customer_360 AS
WITH customer_orders AS (
    SELECT
        customer_id,
        COUNT(order_id) AS total_orders,
        COUNT(CASE WHEN order_status = 'DELIVERED' THEN 1 END) AS delivered_orders,
        COUNT(CASE WHEN order_status = 'CANCELLED' THEN 1 END) AS cancelled_orders,
        COALESCE(SUM(CASE WHEN payment_status = 'PAID' THEN total_amount ELSE 0.00 END), 0.00) AS lifetime_spend,
        ROUND(AVG(CASE WHEN payment_status = 'PAID' THEN total_amount END), 2) AS avg_order_value,
        COALESCE(SUM(CASE WHEN payment_status = 'PAID' THEN discount_amount ELSE 0.00 END), 0.00) AS total_discounts_claimed,
        MIN(CAST(order_date AS DATE)) AS first_order_date,
        MAX(CAST(order_date AS DATE)) AS last_order_date
    FROM silver.orders
    GROUP BY customer_id
),
preferred_payment AS (
    SELECT
        o.customer_id,
        FIRST(p.payment_method) AS preferred_payment_method
    FROM silver.orders o
    INNER JOIN silver.payments p
        ON o.order_id = p.order_id
    WHERE p.payment_status = 'SUCCESS'
    GROUP BY o.customer_id
),
customer_ratings AS (
    SELECT
        customer_id,
        ROUND(AVG(CAST(rating AS DOUBLE)), 2) AS avg_rating_given,
        COUNT(rating_id) AS total_ratings_submitted
    FROM silver.ratings
    GROUP BY customer_id
)
SELECT
    c.customer_id,
    c.customer_name,
    c.email,
    c.phone,
    c.city,
    c.signup_date,
    c.status AS account_status,
    COALESCE(co.total_orders, 0) AS total_orders,
    COALESCE(co.delivered_orders, 0) AS delivered_orders,
    COALESCE(co.cancelled_orders, 0) AS cancelled_orders,
    COALESCE(co.lifetime_spend, 0.00) AS lifetime_spend,
    COALESCE(co.avg_order_value, 0.00) AS avg_order_value,
    COALESCE(co.total_discounts_claimed, 0.00) AS total_discounts_claimed,
    pp.preferred_payment_method,
    cr.avg_rating_given,
    COALESCE(cr.total_ratings_submitted, 0) AS total_ratings_submitted,
    co.first_order_date,
    co.last_order_date,
    DATEDIFF(CURRENT_DATE(), co.last_order_date) AS days_since_last_order,
    CASE
        WHEN COALESCE(co.delivered_orders, 0) = 0 THEN 'No Completed Orders'
        WHEN co.delivered_orders = 1 THEN 'One-Time Buyer'
        WHEN co.delivered_orders BETWEEN 2 AND 4 THEN 'Repeat Customer'
        ELSE 'VIP / Loyal'
    END AS customer_segment,
    CURRENT_TIMESTAMP() AS gold_timestamp
FROM silver.customers c
LEFT JOIN customer_orders co
    ON c.customer_id = co.customer_id
LEFT JOIN preferred_payment pp
    ON c.customer_id = pp.customer_id
LEFT JOIN customer_ratings cr
    ON c.customer_id = cr.customer_id;