{{ config(materialized='view') }}

-- Evaluate alert trigger conditions for operational monitoring.
SELECT
    *,
    CASE WHEN churn_risk = 'high' AND days_since_last_order > 60 THEN 1 ELSE 0 END AS alert_churn_risk,
    CASE WHEN data_quality_flag = 'suspect'                      THEN 1 ELSE 0 END AS alert_data_quality,
    CASE WHEN cancelled_amount > 400                             THEN 1 ELSE 0 END AS alert_high_cancellation,
    CASE WHEN propensity_decile = 1 AND retention_status = 'lapsed' THEN 1 ELSE 0 END AS alert_high_value_lapsed
FROM {{ ref('seq_model_35_priority_queue') }}
