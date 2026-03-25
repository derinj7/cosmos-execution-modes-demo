{{ config(materialized='table') }}

-- Fourth checkpoint: materialise the scored, actioned, compliance-checked dataset.
SELECT *
FROM {{ ref('seq_model_39_compliance_check') }}
