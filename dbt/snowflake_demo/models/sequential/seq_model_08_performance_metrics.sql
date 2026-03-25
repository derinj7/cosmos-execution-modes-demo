{{ config(materialized='view') }}

-- Add percentile ranks for key metrics.
SELECT
    *,
    PERCENT_RANK() OVER (ORDER BY amount)                 AS amount_percentile,
    PERCENT_RANK() OVER (ORDER BY customer_total_revenue) AS revenue_percentile,
    PERCENT_RANK() OVER (ORDER BY customer_order_count)   AS frequency_percentile,
    NTILE(10)      OVER (ORDER BY customer_total_revenue) AS revenue_decile
FROM {{ ref('seq_model_07_ml_features') }}
