{{ config(materialized='view') }}

-- Estimate customer lifetime value using a simple formula.
SELECT
    *,
    ROUND(avg_revenue_per_order * customer_order_count * 12, 2) AS annualised_ltv,
    ROUND(
        avg_revenue_per_order
        * GREATEST(customer_order_count, 1)
        * CASE churn_risk WHEN 'low' THEN 24 WHEN 'medium' THEN 12 ELSE 3 END,
        2
    ) AS projected_ltv
FROM {{ ref('seq_model_18_engagement_score') }}
