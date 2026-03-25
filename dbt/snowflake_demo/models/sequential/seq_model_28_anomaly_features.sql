{{ config(materialized='view') }}

-- Compute z-score approximation for anomaly detection.
SELECT
    *,
    ROUND(
        (amount - AVG(amount) OVER ()) / NULLIF(STDDEV(amount) OVER (), 0),
        4
    ) AS amount_zscore,
    ROUND(
        (revenue - AVG(revenue) OVER ()) / NULLIF(STDDEV(revenue) OVER (), 0),
        4
    ) AS revenue_zscore
FROM {{ ref('seq_model_27_forecast_features') }}
