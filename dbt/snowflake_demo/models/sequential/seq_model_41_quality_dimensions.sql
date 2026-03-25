{{ config(materialized='view') }}

-- Aggregate data quality dimensions per order.
SELECT
    *,
    (is_complete_record + is_valid_transaction + within_retention_window)::FLOAT / 3 AS quality_score
FROM {{ ref('seq_model_40_fourth_checkpoint') }}
