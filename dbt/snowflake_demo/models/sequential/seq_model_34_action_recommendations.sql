{{ config(materialized='view') }}

-- Map each customer to a recommended marketing action.
SELECT
    *,
    CASE
        WHEN propensity_decile <= 2  AND churn_risk = 'low'    THEN 'upsell_campaign'
        WHEN propensity_decile <= 2  AND churn_risk != 'low'   THEN 'retention_offer'
        WHEN propensity_decile <= 5  AND rfm_label = 'at_risk' THEN 'win_back_email'
        WHEN propensity_decile <= 5                            THEN 'nurture_sequence'
        ELSE 'low_priority_touch'
    END AS recommended_action
FROM {{ ref('seq_model_33_score_deciles') }}
