{{ config(materialized='view') }}

-- Compute operational KPIs per region and channel.
SELECT
    *,
    COUNT(*) OVER (PARTITION BY region, acquisition_channel)          AS region_channel_order_count,
    SUM(revenue) OVER (PARTITION BY region)                           AS region_total_revenue,
    AVG(propensity_score) OVER (PARTITION BY acquisition_channel)     AS channel_avg_propensity,
    SUM(alert_churn_risk) OVER (PARTITION BY region)                  AS region_churn_alert_count
FROM {{ ref('seq_model_36_alert_conditions') }}
