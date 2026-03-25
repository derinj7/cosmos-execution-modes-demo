{{ config(materialized='view') }}

-- Assign churn risk and customer segment based on order behaviour.
SELECT
    *,
    CASE
        WHEN customer_order_count = 1 AND status = 'cancelled' THEN 'high'
        WHEN customer_order_count <= 2                         THEN 'medium'
        ELSE 'low'
    END AS churn_risk,
    CASE
        WHEN customer_total_revenue > 1500 THEN 'vip'
        WHEN customer_total_revenue > 500  THEN 'premium'
        ELSE 'standard'
    END AS customer_segment,
    DATEDIFF('day', customer_last_order_date, CURRENT_DATE()) AS days_since_last_order
FROM {{ ref('seq_model_05_aggregation') }}
