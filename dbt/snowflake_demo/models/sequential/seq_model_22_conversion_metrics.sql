{{ config(materialized='view') }}

-- Add conversion flag and conversion-related metrics.
SELECT
    *,
    CASE WHEN status = 'completed' THEN 1 ELSE 0 END AS is_converted,
    ROUND(revenue / NULLIF(amount, 0), 4)             AS conversion_rate_proxy,
    CASE
        WHEN funnel_stage IN ('loyal', 'first_purchase') THEN 'high_value_convert'
        WHEN funnel_stage = 'consideration'              THEN 'potential_convert'
        ELSE 'non_convert'
    END AS conversion_bucket
FROM {{ ref('seq_model_21_funnel_stage') }}
