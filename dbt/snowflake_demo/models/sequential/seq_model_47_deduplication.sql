{{ config(materialized='view') }}

-- Deduplicate on order_id, keeping the record with the highest quality_score.
SELECT *
FROM (
    SELECT
        *,
        ROW_NUMBER() OVER (PARTITION BY order_id ORDER BY quality_score DESC, outreach_priority_rank ASC) AS dedup_rank
    FROM {{ ref('seq_model_46_pre_final_validation') }}
    WHERE missing_order_id = 0 AND missing_customer_id = 0
)
WHERE dedup_rank = 1
