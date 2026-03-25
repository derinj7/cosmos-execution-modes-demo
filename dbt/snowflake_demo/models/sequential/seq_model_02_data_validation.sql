{{ config(materialized='view') }}

-- Filter out records that fail basic data quality checks.
SELECT *
FROM {{ ref('seq_model_01_raw_data') }}
WHERE order_id IS NOT NULL
  AND customer_id IS NOT NULL
  AND product_id IS NOT NULL
  AND amount > 0
  AND order_date IS NOT NULL
  AND status IN ('completed', 'pending', 'cancelled')
  AND rating BETWEEN 1 AND 5
