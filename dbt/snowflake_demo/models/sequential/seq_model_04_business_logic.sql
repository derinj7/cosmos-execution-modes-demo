{{ config(materialized='view') }}

-- Classify orders into tiers and compute recognised revenue.
SELECT
    *,
    CASE
        WHEN amount < 50  THEN 'small'
        WHEN amount < 150 THEN 'medium'
        WHEN amount < 350 THEN 'large'
        ELSE 'enterprise'
    END AS order_tier,
    CASE WHEN status = 'completed' THEN amount ELSE 0 END AS revenue,
    CASE WHEN status = 'cancelled' THEN amount ELSE 0 END AS cancelled_amount
FROM {{ ref('seq_model_03_data_enrichment') }}
