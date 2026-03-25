{{ config(materialized='view') }}

-- Run basic compliance and data governance checks.
SELECT
    *,
    CASE WHEN customer_id IS NULL OR product_id IS NULL THEN 0 ELSE 1 END AS is_complete_record,
    CASE WHEN amount > 0 AND order_date <= CURRENT_DATE()               THEN 1 ELSE 0 END AS is_valid_transaction,
    CASE WHEN DATEDIFF('day', order_date, CURRENT_DATE()) <= 730        THEN 1 ELSE 0 END AS within_retention_window
FROM {{ ref('seq_model_38_executive_summary_prep') }}
