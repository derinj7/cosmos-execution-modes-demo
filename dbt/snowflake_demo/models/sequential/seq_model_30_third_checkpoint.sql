{{ config(materialized='table') }}

-- Third checkpoint: materialise the analytics-enriched, quality-flagged dataset.
SELECT *
FROM {{ ref('seq_model_29_outlier_flags') }}
