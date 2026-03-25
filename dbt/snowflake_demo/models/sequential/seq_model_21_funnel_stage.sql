{{ config(materialized='view') }}

-- Classify orders into marketing funnel stages.
SELECT
    *,
    CASE
        WHEN customer_order_count = 1 AND status = 'completed' THEN 'first_purchase'
        WHEN customer_order_count = 1 AND status = 'pending'   THEN 'consideration'
        WHEN customer_order_count = 1 AND status = 'cancelled' THEN 'churned_early'
        WHEN customer_order_count >= 2 AND retention_status = 'retained' THEN 'loyal'
        ELSE 'returning'
    END AS funnel_stage
FROM {{ ref('seq_model_20_second_checkpoint') }}
