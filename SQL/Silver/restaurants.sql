-- 1. VALIDATION
SELECT RAISE_ERROR(
    CONCAT('Validation failed in restaurants: ', COUNT(*), ' invalid rows found')
)
FROM {source_view}
WHERE restaurant_id IS NULL
   OR TRIM(COALESCE(restaurant_name, '')) = ''
   OR CAST(rating AS DECIMAL(3,2)) NOT BETWEEN 0.00 AND 5.00
HAVING COUNT(*) > 0;

-- 2. MERGE
MERGE INTO {target_schema}.restaurants AS tgt
USING (
    SELECT
        CAST(restaurant_id AS BIGINT) AS restaurant_id,
        MAX(TRIM(restaurant_name)) AS restaurant_name,
        MAX(TRIM(cuisine)) AS cuisine,
        MAX(TRIM(city)) AS city,
        MAX(TRIM(area)) AS area,
        MAX(CAST(rating AS DECIMAL(3,2))) AS rating,
        MAX(UPPER(TRIM(status))) AS status,
        MAX(CAST(created_at AS TIMESTAMP)) AS created_at,
        MAX(CAST(updated_at AS TIMESTAMP)) AS updated_at,
        MAX(CAST(bronze_timestamp AS TIMESTAMP)) AS bronze_timestamp,
        MAX(CAST(insert_timestamp AS TIMESTAMP)) AS insert_timestamp
    FROM {source_view}
    WHERE restaurant_id IS NOT NULL
    GROUP BY CAST(restaurant_id AS BIGINT)
) AS src
ON tgt.restaurant_id = src.restaurant_id
WHEN MATCHED THEN UPDATE SET
    tgt.restaurant_name = src.restaurant_name,
    tgt.cuisine = src.cuisine,
    tgt.city = src.city,
    tgt.area = src.area,
    tgt.rating = src.rating,
    tgt.status = src.status,
    tgt.created_at = src.created_at,
    tgt.updated_at = src.updated_at,
    tgt.bronze_timestamp = src.bronze_timestamp,
    tgt.insert_timestamp = src.insert_timestamp,
    tgt.silver_timestamp = CURRENT_TIMESTAMP()
WHEN NOT MATCHED THEN INSERT (
    restaurant_id, restaurant_name, cuisine, city, area, rating, status,
    created_at, updated_at, bronze_timestamp, insert_timestamp, silver_timestamp
) VALUES (
    src.restaurant_id, src.restaurant_name, src.cuisine, src.city, src.area,
    src.rating, src.status, src.created_at, src.updated_at,
    src.bronze_timestamp, src.insert_timestamp, CURRENT_TIMESTAMP()
);