{{ config(materialized='view') }}

-- Add per-customer window aggregates.
SELECT
    *,
    SUM(revenue)    OVER (PARTITION BY customer_id)                                                              AS customer_total_revenue,
    COUNT(*)        OVER (PARTITION BY customer_id)                                                              AS customer_order_count,
    AVG(amount)     OVER (PARTITION BY customer_id)                                                              AS customer_avg_order_value,
    SUM(revenue)    OVER (PARTITION BY customer_id ORDER BY order_date ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS customer_cumulative_revenue,
    MAX(order_date) OVER (PARTITION BY customer_id)                                                              AS customer_last_order_date
FROM {{ ref('seq_model_04_business_logic') }}
