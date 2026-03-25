{{ config(materialized='view') }}

-- Last-mile validation before the final output table.
SELECT
    *,
    CASE WHEN order_id         IS NULL THEN 1 ELSE 0 END AS missing_order_id,
    CASE WHEN customer_id      IS NULL THEN 1 ELSE 0 END AS missing_customer_id,
    CASE WHEN propensity_score IS NULL THEN 1 ELSE 0 END AS missing_score,
    CASE WHEN projected_ltv    IS NULL THEN 1 ELSE 0 END AS missing_ltv
FROM {{ ref('seq_model_45_reporting_layer') }}
