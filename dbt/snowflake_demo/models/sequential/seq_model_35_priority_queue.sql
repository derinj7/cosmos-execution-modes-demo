{{ config(materialized='view') }}

-- Rank orders by combined priority for outreach scheduling.
SELECT
    *,
    ROW_NUMBER() OVER (
        ORDER BY propensity_score DESC, projected_ltv DESC, days_since_last_order ASC
    ) AS outreach_priority_rank
FROM {{ ref('seq_model_34_action_recommendations') }}
