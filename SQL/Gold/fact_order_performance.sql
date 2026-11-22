CREATE OR REPLACE TABLE gold.fact_order_performance AS
WITH order_lifecycle AS (
    SELECT
        order_id,
        MIN(CASE WHEN status = 'PLACED' THEN CAST(status_timestamp AS TIMESTAMP) END) AS placed_ts,
        MIN(CASE WHEN status = 'PREPARING' THEN CAST(status_timestamp AS TIMESTAMP) END) AS preparing_ts,
        MIN(CASE WHEN status = 'OUT_FOR_DELIVERY' THEN CAST(status_timestamp AS TIMESTAMP) END) AS out_for_delivery_ts,
        MIN(CASE WHEN status = 'DELIVERED' THEN CAST(status_timestamp AS TIMESTAMP) END) AS delivered_ts
    FROM silver.order_status
    GROUP BY order_id
)
SELECT
    o.order_id,
    CAST(o.order_date AS DATE) AS order_date,
    o.order_date AS order_timestamp,
    o.customer_id,
    c.customer_name,
    c.city AS customer_city,
    o.restaurant_id,
    r.restaurant_name,
    r.cuisine,
    r.city AS restaurant_city,
    r.area AS restaurant_area,
    o.order_status,
    o.payment_status,
    p.payment_method,
    o.subtotal,
    o.delivery_fee,
    o.discount_amount,
    o.total_amount,
    d.driver_id,
    d.delivery_status,
    ROUND((UNIX_TIMESTAMP(l.preparing_ts) - UNIX_TIMESTAMP(l.placed_ts)) / 60.0, 2) AS acceptance_mins,
    ROUND((UNIX_TIMESTAMP(CAST(d.pickup_time AS TIMESTAMP)) - UNIX_TIMESTAMP(l.preparing_ts)) / 60.0, 2) AS prep_time_mins,
    ROUND((UNIX_TIMESTAMP(CAST(d.delivery_time AS TIMESTAMP)) - UNIX_TIMESTAMP(CAST(d.pickup_time AS TIMESTAMP))) / 60.0, 2) AS transit_time_mins,
    ROUND((UNIX_TIMESTAMP(CAST(d.delivery_time AS TIMESTAMP)) - UNIX_TIMESTAMP(l.placed_ts)) / 60.0, 2) AS total_fulfillment_mins,
    rt.rating AS customer_rating,
    rt.review AS customer_review,
    CURRENT_TIMESTAMP() AS gold_timestamp
FROM silver.orders o
LEFT JOIN silver.customers c
    ON o.customer_id = c.customer_id
LEFT JOIN silver.restaurants r
    ON o.restaurant_id = r.restaurant_id
LEFT JOIN silver.deliveries d
    ON o.order_id = d.order_id
LEFT JOIN silver.payments p
    ON o.order_id = p.order_id
LEFT JOIN silver.ratings rt
    ON o.order_id = rt.order_id
LEFT JOIN order_lifecycle l
    ON o.order_id = l.order_id;