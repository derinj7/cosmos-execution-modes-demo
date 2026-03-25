{{ config(materialized='view') }}

-- Derive time-window features useful for demand forecasting.
SELECT
    *,
    AVG(amount) OVER (
        PARTITION BY product_id
        ORDER BY order_date
        ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
    ) AS product_7d_moving_avg_amount,
    SUM(revenue) OVER (
        PARTITION BY product_category
        ORDER BY order_date
        ROWS BETWEEN 29 PRECEDING AND CURRENT ROW
    ) AS category_30d_rolling_revenue
FROM {{ ref('seq_model_26_demand_signals') }}
