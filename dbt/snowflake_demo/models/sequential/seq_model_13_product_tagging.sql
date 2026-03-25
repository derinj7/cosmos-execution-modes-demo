{{ config(materialized='view') }}

-- Tag products into categories based on product_id ranges.
SELECT
    *,
    CASE
        WHEN product_id BETWEEN 1  AND 10 THEN 'electronics'
        WHEN product_id BETWEEN 11 AND 20 THEN 'apparel'
        WHEN product_id BETWEEN 21 AND 30 THEN 'home_goods'
        WHEN product_id BETWEEN 31 AND 40 THEN 'sports'
        ELSE 'other'
    END AS product_category,
    CASE
        WHEN product_id <= 25 THEN 'core'
        ELSE 'extended'
    END AS product_line
FROM {{ ref('seq_model_12_rfm_composite') }}
