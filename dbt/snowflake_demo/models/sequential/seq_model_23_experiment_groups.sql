{{ config(materialized='view') }}

-- Randomly assign orders to A/B experiment groups using customer_id.
SELECT
    *,
    CASE WHEN MOD(customer_id, 2) = 0 THEN 'control' ELSE 'treatment' END AS experiment_group,
    CASE WHEN MOD(customer_id, 3) = 0 THEN 'variant_a'
         WHEN MOD(customer_id, 3) = 1 THEN 'variant_b'
         ELSE 'control'
    END AS multivariate_group
FROM {{ ref('seq_model_22_conversion_metrics') }}
