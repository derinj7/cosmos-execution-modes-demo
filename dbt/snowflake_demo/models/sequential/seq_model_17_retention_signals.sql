{{ config(materialized='view') }}

-- Flag customers showing retention or lapse signals.
SELECT
    *,
    CASE
        WHEN customer_order_count >= 3 AND days_since_last_order <= 60 THEN 'retained'
        WHEN customer_order_count >= 2 AND days_since_last_order <= 120 THEN 'at_risk'
        ELSE 'lapsed'
    END AS retention_status,
    CASE WHEN is_recent_customer = 1 AND customer_order_count >= 2 THEN 1 ELSE 0 END AS repeat_recent_buyer
FROM {{ ref('seq_model_16_cohort_assignment') }}
