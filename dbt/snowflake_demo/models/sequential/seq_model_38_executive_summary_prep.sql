{{ config(materialized='view') }}

-- Attach executive-level flags for dashboard consumption.
SELECT
    *,
    CASE WHEN revenue_decile = 10 THEN 'top_decile'
         WHEN revenue_decile >= 7 THEN 'high_value'
         WHEN revenue_decile >= 4 THEN 'mid_value'
         ELSE 'low_value'
    END AS executive_segment,
    CASE
        WHEN projected_ltv > 5000 THEN 'strategic_account'
        WHEN projected_ltv > 1000 THEN 'growth_account'
        ELSE 'standard_account'
    END AS account_tier
FROM {{ ref('seq_model_37_operational_metrics') }}
