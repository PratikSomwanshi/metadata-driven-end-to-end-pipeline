-- 1. VALIDATION
SELECT RAISE_ERROR(
    CONCAT('Validation failed in menu_items: ', COUNT(*), ' invalid rows found')
)
FROM {source_view}
WHERE menu_item_id IS NULL
   OR restaurant_id IS NULL
   OR CAST(price AS DECIMAL(10,2)) < 0
HAVING COUNT(*) > 0;

-- 2. MERGE
MERGE INTO {target_schema}.menu_items AS tgt
USING (
    SELECT
        CAST(menu_item_id AS BIGINT) AS menu_item_id,
        MAX(CAST(restaurant_id AS BIGINT)) AS restaurant_id,
        MAX(TRIM(item_name)) AS item_name,
        MAX(TRIM(category)) AS category,
        MAX(CAST(price AS DECIMAL(10,2))) AS price,
        MAX(CAST(is_available AS BOOLEAN)) AS is_available,
        MAX(CAST(created_at AS TIMESTAMP)) AS created_at,
        MAX(CAST(updated_at AS TIMESTAMP)) AS updated_at,
        MAX(CAST(bronze_timestamp AS TIMESTAMP)) AS bronze_timestamp,
        MAX(CAST(insert_timestamp AS TIMESTAMP)) AS insert_timestamp
    FROM {source_view}
    WHERE menu_item_id IS NOT NULL
    GROUP BY CAST(menu_item_id AS BIGINT)
) AS src
ON tgt.menu_item_id = src.menu_item_id
WHEN MATCHED THEN UPDATE SET
    tgt.restaurant_id = src.restaurant_id,
    tgt.item_name = src.item_name,
    tgt.category = src.category,
    tgt.price = src.price,
    tgt.is_available = src.is_available,
    tgt.created_at = src.created_at,
    tgt.updated_at = src.updated_at,
    tgt.bronze_timestamp = src.bronze_timestamp,
    tgt.insert_timestamp = src.insert_timestamp,
    tgt.silver_timestamp = CURRENT_TIMESTAMP()
WHEN NOT MATCHED THEN INSERT (
    menu_item_id, restaurant_id, item_name, category, price, is_available,
    created_at, updated_at, bronze_timestamp, insert_timestamp, silver_timestamp
) VALUES (
    src.menu_item_id, src.restaurant_id, src.item_name, src.category, src.price,
    src.is_available, src.created_at, src.updated_at, src.bronze_timestamp,
    src.insert_timestamp, CURRENT_TIMESTAMP()
);