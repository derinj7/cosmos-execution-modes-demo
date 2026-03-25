{{ config(materialized='view') }}

-- Identify records that are candidates for archival (older than 1 year).
SELECT
    *,
    CASE
        WHEN within_retention_window = 0            THEN 'archive'
        WHEN DATEDIFF('day', order_date, CURRENT_DATE()) > 365 THEN 'review'
        ELSE 'active'
    END AS archival_status
FROM {{ ref('seq_model_42_governance_tags') }}
