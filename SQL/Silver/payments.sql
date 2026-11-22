-- 1. VALIDATION
SELECT RAISE_ERROR(
    CONCAT('Validation failed in payments: ', COUNT(*), ' invalid rows found')
)
FROM {source_view}
WHERE payment_id IS NULL
   OR order_id IS NULL
   OR CAST(amount AS DECIMAL(10,2)) < 0
   OR UPPER(TRIM(payment_status)) NOT IN ('SUCCESS', 'FAILED', 'PENDING', 'REFUNDED')
HAVING COUNT(*) > 0;

-- 2. MERGE
MERGE INTO {target_schema}.payments AS tgt
USING (
    SELECT
        CAST(payment_id AS BIGINT) AS payment_id,
        MAX(CAST(order_id AS BIGINT)) AS order_id,
        MAX(UPPER(TRIM(payment_method))) AS payment_method,
        MAX(CAST(amount AS DECIMAL(10,2))) AS amount,
        MAX(UPPER(TRIM(payment_status))) AS payment_status,
        MAX(CAST(payment_timestamp AS TIMESTAMP)) AS payment_timestamp,
        MAX(CAST(updated_at AS TIMESTAMP)) AS updated_at,
        MAX(CAST(bronze_timestamp AS TIMESTAMP)) AS bronze_timestamp,
        MAX(CAST(insert_timestamp AS TIMESTAMP)) AS insert_timestamp
    FROM {source_view}
    WHERE payment_id IS NOT NULL
    GROUP BY CAST(payment_id AS BIGINT)
) AS src
ON tgt.payment_id = src.payment_id
WHEN MATCHED THEN UPDATE SET
    tgt.order_id = src.order_id,
    tgt.payment_method = src.payment_method,
    tgt.amount = src.amount,
    tgt.payment_status = src.payment_status,
    tgt.payment_timestamp = src.payment_timestamp,
    tgt.updated_at = src.updated_at,
    tgt.bronze_timestamp = src.bronze_timestamp,
    tgt.insert_timestamp = src.insert_timestamp,
    tgt.silver_timestamp = CURRENT_TIMESTAMP()
WHEN NOT MATCHED THEN INSERT (
    payment_id, order_id, payment_method, amount, payment_status,
    payment_timestamp, updated_at, bronze_timestamp, insert_timestamp, silver_timestamp
) VALUES (
    src.payment_id, src.order_id, src.payment_method, src.amount, src.payment_status,
    src.payment_timestamp, src.updated_at, src.bronze_timestamp, src.insert_timestamp,
    CURRENT_TIMESTAMP()
);