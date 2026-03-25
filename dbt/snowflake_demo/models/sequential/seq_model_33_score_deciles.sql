{{ config(materialized='view') }}

-- Bin propensity scores into deciles for targeting.
SELECT
    *,
    NTILE(10) OVER (ORDER BY propensity_score DESC) AS propensity_decile,
    PERCENT_RANK() OVER (ORDER BY propensity_score) AS propensity_percentile
FROM {{ ref('seq_model_32_model_scoring') }}
