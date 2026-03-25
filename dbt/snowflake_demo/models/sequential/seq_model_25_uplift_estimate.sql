{{ config(materialized='view') }}

-- Estimate treatment uplift vs control group.
SELECT
    *,
    CASE
        WHEN experiment_group = 'treatment'
        THEN ROUND(group_conversion_rate - AVG(group_conversion_rate) OVER (), 4)
        ELSE 0
    END AS conversion_uplift,
    CASE
        WHEN engagement_score > group_avg_engagement THEN 'above_average'
        ELSE 'below_average'
    END AS engagement_vs_group
FROM {{ ref('seq_model_24_experiment_metrics') }}
