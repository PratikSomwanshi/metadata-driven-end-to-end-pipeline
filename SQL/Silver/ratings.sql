-- 1. VALIDATION
SELECT RAISE_ERROR(
    CONCAT('Validation failed in ratings: ', COUNT(*), ' invalid rows found')
)
FROM {source_view}
WHERE rating_id IS NULL
   OR order_id IS NULL
   OR customer_id IS NULL
   OR restaurant_id IS NULL
   OR CAST(rating AS INT) NOT BETWEEN 1 AND 5
HAVING COUNT(*) > 0;

-- 2. MERGE
MERGE INTO {target_schema}.ratings AS tgt
USING (
    SELECT
        CAST(rating_id AS BIGINT) AS rating_id,
        MAX(CAST(order_id AS BIGINT)) AS order_id,
        MAX(CAST(customer_id AS BIGINT)) AS customer_id,
        MAX(CAST(restaurant_id AS BIGINT)) AS restaurant_id,
        MAX(CAST(rating AS INT)) AS rating,
        MAX(TRIM(review)) AS review,
        MAX(CAST(created_at AS TIMESTAMP)) AS created_at,
        MAX(CAST(updated_at AS TIMESTAMP)) AS updated_at,
        MAX(CAST(bronze_timestamp AS TIMESTAMP)) AS bronze_timestamp,
        MAX(CAST(insert_timestamp AS TIMESTAMP)) AS insert_timestamp
    FROM {source_view}
    WHERE rating_id IS NOT NULL
    GROUP BY CAST(rating_id AS BIGINT)
) AS src
ON tgt.rating_id = src.rating_id
WHEN MATCHED THEN UPDATE SET
    tgt.order_id = src.order_id,
    tgt.customer_id = src.customer_id,
    tgt.restaurant_id = src.restaurant_id,
    tgt.rating = src.rating,
    tgt.review = src.review,
    tgt.created_at = src.created_at,
    tgt.updated_at = src.updated_at,
    tgt.bronze_timestamp = src.bronze_timestamp,
    tgt.insert_timestamp = src.insert_timestamp,
    tgt.silver_timestamp = CURRENT_TIMESTAMP()
WHEN NOT MATCHED THEN INSERT (
    rating_id, order_id, customer_id, restaurant_id, rating, review,
    created_at, updated_at, bronze_timestamp, insert_timestamp, silver_timestamp
) VALUES (
    src.rating_id, src.order_id, src.customer_id, src.restaurant_id, src.rating,
    src.review, src.created_at, src.updated_at, src.bronze_timestamp,
    src.insert_timestamp, CURRENT_TIMESTAMP()
);