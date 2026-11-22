CREATE OR REPLACE TABLE gold.agg_restaurant_menu_performance AS
WITH item_sales AS (
    SELECT
        oi.menu_item_id,
        COUNT(DISTINCT CASE WHEN o.order_status = 'DELIVERED' THEN o.order_id END) AS completed_orders,
        COUNT(DISTINCT CASE WHEN o.order_status = 'CANCELLED' THEN o.order_id END) AS cancelled_orders,
        COALESCE(SUM(CASE WHEN o.order_status = 'DELIVERED' THEN oi.quantity ELSE 0 END), 0) AS total_units_sold,
        COALESCE(SUM(CASE WHEN o.order_status = 'DELIVERED' THEN oi.item_total ELSE 0.00 END), 0.00) AS gross_item_revenue
    FROM silver.order_items oi
    INNER JOIN silver.orders o
        ON oi.order_id = o.order_id
    GROUP BY oi.menu_item_id
),
restaurant_reviews AS (
    SELECT
        restaurant_id,
        ROUND(AVG(CAST(rating AS DOUBLE)), 2) AS avg_verified_order_rating,
        COUNT(rating_id) AS total_reviews
    FROM silver.ratings
    GROUP BY restaurant_id
)
SELECT
    r.restaurant_id,
    r.restaurant_name,
    r.cuisine,
    r.city,
    r.area,
    r.status AS restaurant_status,
    r.rating AS listed_restaurant_rating,
    COALESCE(rr.avg_verified_order_rating, r.rating) AS avg_verified_order_rating,
    COALESCE(rr.total_reviews, 0) AS total_reviews,
    m.menu_item_id,
    m.item_name,
    m.category AS item_category,
    m.price AS current_menu_price,
    m.is_available,
    COALESCE(s.completed_orders, 0) AS completed_orders,
    COALESCE(s.cancelled_orders, 0) AS cancelled_orders,
    COALESCE(s.total_units_sold, 0) AS total_units_sold,
    COALESCE(s.gross_item_revenue, 0.00) AS gross_item_revenue,
    CURRENT_TIMESTAMP() AS gold_timestamp
FROM silver.restaurants r
INNER JOIN silver.menu_items m
    ON r.restaurant_id = m.restaurant_id
LEFT JOIN item_sales s
    ON m.menu_item_id = s.menu_item_id
LEFT JOIN restaurant_reviews rr
    ON r.restaurant_id = rr.restaurant_id;