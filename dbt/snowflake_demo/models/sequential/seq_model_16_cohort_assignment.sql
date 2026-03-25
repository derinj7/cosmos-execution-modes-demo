{{ config(materialized='view') }}

-- Assign an acquisition cohort quarter based on the customer's first order year/quarter.
SELECT
    *,
    CONCAT(
        order_year::VARCHAR, '-Q', order_quarter::VARCHAR
    ) AS order_cohort,
    CASE
        WHEN order_year = YEAR(CURRENT_DATE()) THEN 'current_year'
        ELSE 'prior_year'
    END AS cohort_class
FROM {{ ref('seq_model_15_geographic_proxy') }}
