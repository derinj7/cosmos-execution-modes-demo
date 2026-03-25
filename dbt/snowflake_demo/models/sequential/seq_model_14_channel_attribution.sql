{{ config(materialized='view') }}

-- Assign acquisition channel based on customer_id parity (proxy for source).
SELECT
    *,
    CASE MOD(customer_id, 4)
        WHEN 0 THEN 'organic_search'
        WHEN 1 THEN 'paid_search'
        WHEN 2 THEN 'email'
        ELSE 'direct'
    END AS acquisition_channel,
    CASE WHEN MOD(customer_id, 2) = 0 THEN 'mobile' ELSE 'desktop' END AS device_type
FROM {{ ref('seq_model_13_product_tagging') }}
