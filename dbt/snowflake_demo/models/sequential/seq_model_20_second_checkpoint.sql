{{ config(materialized='table') }}

-- Second checkpoint: materialise the customer-enriched dataset.
SELECT *
FROM {{ ref('seq_model_19_ltv_estimate') }}
