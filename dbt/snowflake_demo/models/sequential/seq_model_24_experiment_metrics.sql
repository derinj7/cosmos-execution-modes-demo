{{ config(materialized='view') }}

-- Compute per-group uplift metrics for the experiment.
SELECT
    *,
    AVG(is_converted)   OVER (PARTITION BY experiment_group) AS group_conversion_rate,
    AVG(amount)         OVER (PARTITION BY experiment_group) AS group_avg_order_value,
    COUNT(*)            OVER (PARTITION BY experiment_group) AS group_size,
    AVG(engagement_score) OVER (PARTITION BY experiment_group) AS group_avg_engagement
FROM {{ ref('seq_model_23_experiment_groups') }}
