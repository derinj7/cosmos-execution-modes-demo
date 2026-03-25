{{ config(materialized='view') }}

-- Derive date-based attributes from order_date.
SELECT
    *,
    YEAR(order_date)      AS order_year,
    MONTH(order_date)     AS order_month,
    QUARTER(order_date)   AS order_quarter,
    DAYOFWEEK(order_date) AS order_day_of_week,
    CASE
        WHEN MONTH(order_date) IN (12, 1, 2) THEN 'winter'
        WHEN MONTH(order_date) IN (3, 4, 5)  THEN 'spring'
        WHEN MONTH(order_date) IN (6, 7, 8)  THEN 'summer'
        ELSE 'fall'
    END AS season
FROM {{ ref('seq_model_02_data_validation') }}
