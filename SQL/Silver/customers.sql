SELECT RAISE_ERROR(
    CONCAT('Validation failed in customers: ', COUNT(*), ' invalid rows found')
)
FROM {source_view}
WHERE customer_id IS NULL
   OR TRIM(COALESCE(customer_name, '')) = ''
   OR UPPER(TRIM(status)) NOT IN ('ACTIVE', 'INACTIVE')
HAVING COUNT(*) > 0;

MERGE INTO {target_schema}.customers AS tgt
USING (
    SELECT
        CAST(customer_id AS BIGINT) AS customer_id,
        MAX(TRIM(customer_name)) AS customer_name,
        MAX(LOWER(TRIM(email))) AS email,
        MAX(TRIM(phone)) AS phone,
        MAX(TRIM(city)) AS city,
        MAX(CAST(signup_date AS DATE)) AS signup_date,
        MAX(UPPER(TRIM(status))) AS status,
        MAX(CAST(created_at AS TIMESTAMP)) AS created_at,
        MAX(CAST(updated_at AS TIMESTAMP)) AS updated_at,
        MAX(CAST(bronze_timestamp AS TIMESTAMP)) AS bronze_timestamp,
        MAX(CAST(insert_timestamp AS TIMESTAMP)) AS insert_timestamp
    FROM {source_view}
    WHERE customer_id IS NOT NULL
    GROUP BY CAST(customer_id AS BIGINT)
) AS src
ON tgt.customer_id = src.customer_id
WHEN MATCHED THEN UPDATE SET
    tgt.customer_name = src.customer_name,
    tgt.email = src.email,
    tgt.phone = src.phone,
    tgt.city = src.city,
    tgt.signup_date = src.signup_date,
    tgt.status = src.status,
    tgt.created_at = src.created_at,
    tgt.updated_at = src.updated_at,
    tgt.bronze_timestamp = src.bronze_timestamp,
    tgt.insert_timestamp = src.insert_timestamp,
    tgt.silver_timestamp = CURRENT_TIMESTAMP()
WHEN NOT MATCHED THEN INSERT (
    customer_id, customer_name, email, phone, city, signup_date, status,
    created_at, updated_at, bronze_timestamp, insert_timestamp, silver_timestamp
) VALUES (
    src.customer_id, src.customer_name, src.email, src.phone, src.city,
    src.signup_date, src.status, src.created_at, src.updated_at,
    src.bronze_timestamp, src.insert_timestamp, CURRENT_TIMESTAMP()
);