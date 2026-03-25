{{ config(materialized='view') }}

-- Remove confirmed outliers to produce a clean analytical dataset.
SELECT *
FROM {{ ref('seq_model_30_third_checkpoint') }}
WHERE data_quality_flag != 'outlier'
