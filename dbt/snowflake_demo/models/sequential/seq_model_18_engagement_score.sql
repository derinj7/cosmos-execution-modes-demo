{{ config(materialized='view') }}

-- Compute a composite engagement score from multiple signals.
SELECT
    *,
    ROUND(
        (recency_score * 0.4)
        + (frequency_score * 0.35)
        + (monetary_score * 0.25)
        + (is_high_rated * 0.5)
        + (is_recent_customer * 0.3),
        2
    ) AS engagement_score
FROM {{ ref('seq_model_17_retention_signals') }}
