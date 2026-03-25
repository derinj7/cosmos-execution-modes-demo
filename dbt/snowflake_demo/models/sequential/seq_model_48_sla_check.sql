{{ config(materialized='view') }}

-- Flag records that breach SLA expectations (orders not processed within 2 days).
SELECT
    *,
    CASE
        WHEN status = 'pending' AND DATEDIFF('day', order_date, CURRENT_DATE()) > 2
        THEN 1 ELSE 0
    END AS breaches_sla,
    DATEDIFF('day', order_date, CURRENT_DATE()) AS order_age_days
FROM {{ ref('seq_model_47_deduplication') }}
