{{ config(materialized='view') }}

-- Compute composite RFM score and label.
SELECT
    *,
    recency_score + frequency_score + monetary_score AS rfm_score,
    CASE
        WHEN recency_score + frequency_score + monetary_score >= 8 THEN 'champions'
        WHEN recency_score + frequency_score + monetary_score >= 6 THEN 'loyal'
        WHEN recency_score + frequency_score + monetary_score >= 4 THEN 'at_risk'
        ELSE 'lost'
    END AS rfm_label
FROM {{ ref('seq_model_11_customer_segments') }}
