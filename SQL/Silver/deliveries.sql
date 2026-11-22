-- 1. VALIDATION
SELECT RAISE_ERROR(
    CONCAT('Validation failed in deliveries: ', COUNT(*), ' invalid rows found')
)
FROM {source_view}
WHERE delivery_id IS NULL
   OR order_id IS NULL
   OR driver_id IS NULL
   OR UPPER(TRIM(delivery_status)) NOT IN (
       'ASSIGNED', 'PREPARING', 'PICKED_UP', 'OUT_FOR_DELIVERY', 'DELIVERED', 'CANCELLED'
   )
HAVING COUNT(*) > 0;

-- 2. MERGE
MERGE INTO {target_schema}.deliveries AS tgt
USING (
    SELECT
        CAST(delivery_id AS BIGINT) AS delivery_id,
        MAX(CAST(order_id AS BIGINT)) AS order_id,
        MAX(CAST(driver_id AS BIGINT)) AS driver_id,
        MAX(NULLIF(TRIM(CAST(pickup_time AS STRING)), 'NULL')) AS pickup_time,
        MAX(NULLIF(TRIM(CAST(delivery_time AS STRING)), 'NULL')) AS delivery_time,
        MAX(UPPER(TRIM(delivery_status))) AS delivery_status,
        MAX(CAST(updated_at AS TIMESTAMP)) AS updated_at,
        MAX(CAST(bronze_timestamp AS TIMESTAMP)) AS bronze_timestamp,
        MAX(CAST(insert_timestamp AS TIMESTAMP)) AS insert_timestamp
    FROM {source_view}
    WHERE delivery_id IS NOT NULL
    GROUP BY CAST(delivery_id AS BIGINT)
) AS src
ON tgt.delivery_id = src.delivery_id
WHEN MATCHED THEN UPDATE SET
    tgt.order_id = src.order_id,
    tgt.driver_id = src.driver_id,
    tgt.pickup_time = src.pickup_time,
    tgt.delivery_time = src.delivery_time,
    tgt.delivery_status = src.delivery_status,
    tgt.updated_at = src.updated_at,
    tgt.bronze_timestamp = src.bronze_timestamp,
    tgt.insert_timestamp = src.insert_timestamp,
    tgt.silver_timestamp = CURRENT_TIMESTAMP()
WHEN NOT MATCHED THEN INSERT (
    delivery_id, order_id, driver_id, pickup_time, delivery_time,
    delivery_status, updated_at, bronze_timestamp, insert_timestamp, silver_timestamp
) VALUES (
    src.delivery_id, src.order_id, src.driver_id, src.pickup_time, src.delivery_time,
    src.delivery_status, src.updated_at, src.bronze_timestamp, src.insert_timestamp,
    CURRENT_TIMESTAMP()
);