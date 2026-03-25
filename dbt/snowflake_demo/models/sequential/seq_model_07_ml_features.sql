{{ config(materialized='view') }}

-- Compute normalised and ratio features suitable for ML models.
SELECT
    *,
    ROUND(amount / NULLIF(customer_avg_order_value, 0), 4)             AS amount_vs_avg_ratio,
    ROUND(revenue / NULLIF(customer_total_revenue, 0), 4)              AS order_revenue_share,
    ROUND(customer_total_revenue / NULLIF(customer_order_count, 0), 2) AS avg_revenue_per_order,
    CASE WHEN days_since_last_order <= 30 THEN 1 ELSE 0 END            AS is_recent_customer,
    CASE WHEN rating >= 4                 THEN 1 ELSE 0 END            AS is_high_rated
FROM {{ ref('seq_model_06_risk_scoring') }}
