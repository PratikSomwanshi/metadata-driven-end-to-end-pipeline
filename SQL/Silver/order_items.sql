-- 1. VALIDATION
SELECT RAISE_ERROR(
    CONCAT('Validation failed in order_items: ', COUNT(*), ' invalid rows found')
)
FROM {source_view}
WHERE order_item_id IS NULL
   OR order_id IS NULL
   OR menu_item_id IS NULL
   OR CAST(quantity AS INT) <= 0
   OR CAST(unit_price AS DECIMAL(10,2)) < 0
   OR CAST(item_total AS DECIMAL(10,2)) < 0
HAVING COUNT(*) > 0;

-- 2. MERGE
MERGE INTO {target_schema}.order_items AS tgt
USING (
    SELECT
        CAST(order_item_id AS BIGINT) AS order_item_id,
        MAX(CAST(order_id AS BIGINT)) AS order_id,
        MAX(CAST(menu_item_id AS BIGINT)) AS menu_item_id,
        MAX(CAST(quantity AS INT)) AS quantity,
        MAX(CAST(unit_price AS DECIMAL(10,2))) AS unit_price,
        MAX(CAST(item_total AS DECIMAL(10,2))) AS item_total,
        MAX(CAST(created_at AS TIMESTAMP)) AS created_at,
        MAX(CAST(updated_at AS TIMESTAMP)) AS updated_at,
        MAX(CAST(bronze_timestamp AS TIMESTAMP)) AS bronze_timestamp,
        MAX(CAST(insert_timestamp AS TIMESTAMP)) AS insert_timestamp
    FROM {source_view}
    WHERE order_item_id IS NOT NULL
    GROUP BY CAST(order_item_id AS BIGINT)
) AS src
ON tgt.order_item_id = src.order_item_id
WHEN MATCHED THEN UPDATE SET
    tgt.order_id = src.order_id,
    tgt.menu_item_id = src.menu_item_id,
    tgt.quantity = src.quantity,
    tgt.unit_price = src.unit_price,
    tgt.item_total = src.item_total,
    tgt.created_at = src.created_at,
    tgt.updated_at = src.updated_at,
    tgt.bronze_timestamp = src.bronze_timestamp,
    tgt.insert_timestamp = src.insert_timestamp,
    tgt.silver_timestamp = CURRENT_TIMESTAMP()
WHEN NOT MATCHED THEN INSERT (
    order_item_id, order_id, menu_item_id, quantity, unit_price, item_total,
    created_at, updated_at, bronze_timestamp, insert_timestamp, silver_timestamp
) VALUES (
    src.order_item_id, src.order_id, src.menu_item_id, src.quantity, src.unit_price,
    src.item_total, src.created_at, src.updated_at, src.bronze_timestamp,
    src.insert_timestamp, CURRENT_TIMESTAMP()
);