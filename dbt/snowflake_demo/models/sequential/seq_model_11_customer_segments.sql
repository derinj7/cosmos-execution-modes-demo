{{ config(materialized='view') }}

-- RFM-style customer scoring: recency, frequency, monetary.
SELECT
    *,
    CASE
        WHEN days_since_last_order <= 30  THEN 3
        WHEN days_since_last_order <= 90  THEN 2
        ELSE 1
    END AS recency_score,
    CASE
        WHEN customer_order_count >= 10 THEN 3
        WHEN customer_order_count >= 4  THEN 2
        ELSE 1
    END AS frequency_score,
    CASE
        WHEN customer_total_revenue >= 1000 THEN 3
        WHEN customer_total_revenue >= 300  THEN 2
        ELSE 1
    END AS monetary_score
FROM {{ ref('seq_model_10_final_summary') }}
