{{ config(materialized='view') }}

-- Aggregate demand signals by product category and season.
SELECT
    *,
    COUNT(*) OVER (PARTITION BY product_category, season)     AS category_season_demand,
    SUM(revenue) OVER (PARTITION BY product_category)         AS category_total_revenue,
    AVG(amount) OVER (PARTITION BY product_category, region)  AS category_region_avg_amount
FROM {{ ref('seq_model_25_uplift_estimate') }}
