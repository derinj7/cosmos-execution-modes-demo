{{ config(materialized='view') }}

-- Assign a proxy region based on customer_id (no real geo data needed).
SELECT
    *,
    CASE MOD(customer_id, 5)
        WHEN 0 THEN 'northeast'
        WHEN 1 THEN 'southeast'
        WHEN 2 THEN 'midwest'
        WHEN 3 THEN 'southwest'
        ELSE 'west'
    END AS region,
    CASE MOD(customer_id, 10)
        WHEN 0 THEN 'tier_1_city'
        WHEN 1 THEN 'tier_1_city'
        WHEN 2 THEN 'tier_2_city'
        ELSE 'suburban'
    END AS city_tier
FROM {{ ref('seq_model_14_channel_attribution') }}
