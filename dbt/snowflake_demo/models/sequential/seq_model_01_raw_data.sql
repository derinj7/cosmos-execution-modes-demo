{{ config(materialized='table') }}

-- Generates 1000 rows of synthetic order data using Snowflake's GENERATOR.
-- No source tables required.
SELECT
    ROW_NUMBER() OVER (ORDER BY SEQ4())                              AS order_id,
    UNIFORM(1, 200, RANDOM())::INT                                   AS customer_id,
    UNIFORM(1, 50, RANDOM())::INT                                    AS product_id,
    ROUND(UNIFORM(5.0, 500.0, RANDOM()), 2)                          AS amount,
    DATEADD('day', -UNIFORM(0, 364, RANDOM()), CURRENT_DATE())       AS order_date,
    CASE
        WHEN UNIFORM(1, 10, RANDOM()) > 3 THEN 'completed'
        WHEN UNIFORM(1, 10, RANDOM()) > 5 THEN 'pending'
        ELSE 'cancelled'
    END                                                              AS status,
    UNIFORM(1, 5, RANDOM())::INT                                     AS rating
FROM TABLE(GENERATOR(ROWCOUNT => 1000))
