{{ config(materialized='view') }}

-- Compute a propensity-to-buy score using a simple weighted formula.
SELECT
    *,
    ROUND(
        (engagement_score          * 0.30)
        + (rfm_score               * 0.25)
        + (is_recent_customer      * 2.00)
        + (is_high_rated           * 1.00)
        + (repeat_recent_buyer     * 1.50)
        + (revenue_percentile      * 1.50),
        4
    ) AS propensity_score
FROM {{ ref('seq_model_31_cleaned_dataset') }}
