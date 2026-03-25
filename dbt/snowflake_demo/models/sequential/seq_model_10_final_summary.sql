{{ config(materialized='table') }}

-- First major checkpoint: materialise the cleansed, enriched, and scored dataset.
SELECT
    *,
    CURRENT_TIMESTAMP() AS checkpoint_ts
FROM {{ ref('seq_model_09_reporting_prep') }}
