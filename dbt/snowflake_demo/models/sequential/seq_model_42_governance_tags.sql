{{ config(materialized='view') }}

-- Attach data governance and lineage metadata tags.
SELECT
    *,
    'snowflake_demo'      AS source_system,
    'sequential_pipeline' AS pipeline_name,
    CURRENT_DATE()        AS lineage_date,
    CASE
        WHEN quality_score = 1.0 THEN 'gold'
        WHEN quality_score >= 0.67 THEN 'silver'
        ELSE 'bronze'
    END AS data_tier
FROM {{ ref('seq_model_41_quality_dimensions') }}
