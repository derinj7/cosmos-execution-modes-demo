{{ config(materialized='view') }}

-- Flag statistical outliers based on z-score thresholds.
SELECT
    *,
    CASE WHEN ABS(amount_zscore)  > 3 THEN 1 ELSE 0 END AS is_amount_outlier,
    CASE WHEN ABS(revenue_zscore) > 3 THEN 1 ELSE 0 END AS is_revenue_outlier,
    CASE
        WHEN ABS(amount_zscore) > 3 OR ABS(revenue_zscore) > 3 THEN 'outlier'
        WHEN ABS(amount_zscore) > 2 OR ABS(revenue_zscore) > 2 THEN 'suspect'
        ELSE 'normal'
    END AS data_quality_flag
FROM {{ ref('seq_model_28_anomaly_features') }}
