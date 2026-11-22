-- 1. VALIDATION
SELECT RAISE_ERROR(
    CONCAT('Validation failed in order_status: ', COUNT(*), ' invalid rows found')
)
FROM {source_view}
WHERE order_id IS NULL
   OR TRIM(COALESCE(status, '')) = ''
   OR status_timestamp IS NULL
HAVING COUNT(*) > 0;

-- 2. MERGE
MERGE INTO {target_schema}.order_status AS tgt
USING (
    SELECT
        CAST(order_id AS BIGINT) AS order_id,
        UPPER(TRIM(status)) AS status,
        CAST(status_timestamp AS TIMESTAMP) AS status_timestamp,
        MAX(CAST(bronze_timestamp AS TIMESTAMP)) AS bronze_timestamp,
        MAX(CAST(insert_timestamp AS TIMESTAMP)) AS insert_timestamp
    FROM {source_view}
    WHERE order_id IS NOT NULL
      AND status IS NOT NULL
      AND status_timestamp IS NOT NULL
    GROUP BY
        CAST(order_id AS BIGINT),
        UPPER(TRIM(status)),
        CAST(status_timestamp AS TIMESTAMP)
) AS src
ON  tgt.order_id = src.order_id
AND tgt.status = src.status
AND tgt.status_timestamp = src.status_timestamp
WHEN MATCHED THEN UPDATE SET
    tgt.bronze_timestamp = src.bronze_timestamp,
    tgt.insert_timestamp = src.insert_timestamp,
    tgt.silver_timestamp = CURRENT_TIMESTAMP()
WHEN NOT MATCHED THEN INSERT (
    order_id, status, status_timestamp,
    bronze_timestamp, insert_timestamp, silver_timestamp
) VALUES (
    src.order_id, src.status, src.status_timestamp,
    src.bronze_timestamp, src.insert_timestamp, CURRENT_TIMESTAMP()
);