-- 1. VALIDATION
SELECT RAISE_ERROR(
    CONCAT('Validation failed in orders: ', COUNT(*), ' invalid rows found')
)
FROM {source_view}
WHERE order_id IS NULL
   OR customer_id IS NULL
   OR restaurant_id IS NULL
   OR CAST(subtotal AS DECIMAL(10,2)) < 0
   OR CAST(delivery_fee AS DECIMAL(10,2)) < 0
   OR CAST(discount_amount AS DECIMAL(10,2)) < 0
   OR CAST(total_amount AS DECIMAL(10,2)) < 0
HAVING COUNT(*) > 0;

-- 2. MERGE
MERGE INTO {target_schema}.orders AS tgt
USING (
    SELECT
        CAST(order_id AS BIGINT) AS order_id,
        MAX(CAST(customer_id AS BIGINT)) AS customer_id,
        MAX(CAST(restaurant_id AS BIGINT)) AS restaurant_id,
        MAX(CAST(order_date AS TIMESTAMP)) AS order_date,
        MAX(UPPER(TRIM(order_status))) AS order_status,
        MAX(UPPER(TRIM(payment_status))) AS payment_status,
        MAX(CAST(subtotal AS DECIMAL(10,2))) AS subtotal,
        MAX(CAST(delivery_fee AS DECIMAL(10,2))) AS delivery_fee,
        MAX(CAST(discount_amount AS DECIMAL(10,2))) AS discount_amount,
        MAX(CAST(total_amount AS DECIMAL(10,2))) AS total_amount,
        MAX(CAST(created_at AS TIMESTAMP)) AS created_at,
        MAX(CAST(updated_at AS TIMESTAMP)) AS updated_at,
        MAX(CAST(bronze_timestamp AS TIMESTAMP)) AS bronze_timestamp,
        MAX(CAST(insert_timestamp AS TIMESTAMP)) AS insert_timestamp
    FROM {source_view}
    WHERE order_id IS NOT NULL
    GROUP BY CAST(order_id AS BIGINT)
) AS src
ON tgt.order_id = src.order_id
WHEN MATCHED THEN UPDATE SET
    tgt.customer_id = src.customer_id,
    tgt.restaurant_id = src.restaurant_id,
    tgt.order_date = src.order_date,
    tgt.order_status = src.order_status,
    tgt.payment_status = src.payment_status,
    tgt.subtotal = src.subtotal,
    tgt.delivery_fee = src.delivery_fee,
    tgt.discount_amount = src.discount_amount,
    tgt.total_amount = src.total_amount,
    tgt.created_at = src.created_at,
    tgt.updated_at = src.updated_at,
    tgt.bronze_timestamp = src.bronze_timestamp,
    tgt.insert_timestamp = src.insert_timestamp,
    tgt.silver_timestamp = CURRENT_TIMESTAMP()
WHEN NOT MATCHED THEN INSERT (
    order_id, customer_id, restaurant_id, order_date, order_status, payment_status,
    subtotal, delivery_fee, discount_amount, total_amount, created_at, updated_at,
    bronze_timestamp, insert_timestamp, silver_timestamp
) VALUES (
    src.order_id, src.customer_id, src.restaurant_id, src.order_date, src.order_status,
    src.payment_status, src.subtotal, src.delivery_fee, src.discount_amount,
    src.total_amount, src.created_at, src.updated_at, src.bronze_timestamp,
    src.insert_timestamp, CURRENT_TIMESTAMP()
);