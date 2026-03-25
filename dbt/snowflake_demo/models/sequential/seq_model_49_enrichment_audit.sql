{{ config(materialized='view') }}

-- Attach final audit columns tracking pipeline run metadata.
SELECT
    *,
    CURRENT_TIMESTAMP()      AS pipeline_run_ts,
    CURRENT_USER()           AS pipeline_run_by,
    '{{ invocation_id }}'    AS dbt_invocation_id
FROM {{ ref('seq_model_48_sla_check') }}
