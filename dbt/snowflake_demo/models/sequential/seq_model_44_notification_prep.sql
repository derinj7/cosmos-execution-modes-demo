{{ config(materialized='view') }}

-- Determine which orders should trigger a downstream notification.
SELECT
    *,
    GREATEST(alert_churn_risk, alert_data_quality, alert_high_cancellation, alert_high_value_lapsed) AS any_alert,
    CONCAT_WS(', ',
        IFF(alert_churn_risk        = 1, 'churn_risk', NULL),
        IFF(alert_data_quality      = 1, 'data_quality', NULL),
        IFF(alert_high_cancellation = 1, 'high_cancellation', NULL),
        IFF(alert_high_value_lapsed = 1, 'high_value_lapsed', NULL)
    ) AS alert_reasons
FROM {{ ref('seq_model_43_archival_candidates') }}
