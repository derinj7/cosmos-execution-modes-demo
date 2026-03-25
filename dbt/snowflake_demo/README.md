# snowflake_demo dbt Project

This is the dbt project used by the Cosmos execution modes demo. It contains a 50-model sequential pipeline that simulates a realistic e-commerce analytics workflow entirely within Snowflake — no source tables required.

---

## Pipeline Overview

All models live in `models/sequential/` and form a strict linear chain: each model references the previous one via `ref()`. The pipeline is structured in five stages, each ending with a materialized checkpoint table.

| Stage | Models | Description |
|---|---|---|
| Foundation | 01-10 | Raw data generation, validation, enrichment, business logic, aggregation, risk scoring, ML features, performance metrics, reporting prep, first checkpoint |
| Customer Intelligence | 11-20 | Customer segmentation, RFM scoring, product tagging, channel attribution, geographic proxy, cohort assignment, retention signals, engagement scoring, LTV estimation, second checkpoint |
| Experimentation | 21-30 | Funnel stages, conversion metrics, experiment groups, experiment metrics, uplift estimation, demand signals, forecast features, anomaly features, outlier flags, third checkpoint |
| Scoring & Actions | 31-40 | Cleaned dataset, model scoring, score deciles, action recommendations, priority queue, alert conditions, operational metrics, executive summary prep, compliance check, fourth checkpoint |
| Governance & Output | 41-50 | Quality dimensions, governance tags, archival candidates, notification prep, reporting layer, pre-final validation, deduplication, SLA check, enrichment audit, final output |

### Materializations

- **6 checkpoint models** (01, 10, 20, 30, 40, 50): materialized as `table` — durable snapshots at each pipeline stage
- **44 intermediate models**: materialized as `view` — computed on demand, no storage overhead

---

## Synthetic Data Generation

Model `seq_model_01_raw_data` generates 1,000 synthetic order records using Snowflake's native generator:

```sql
SELECT
    ROW_NUMBER() OVER (ORDER BY SEQ4()) AS order_id,
    UNIFORM(1, 200, RANDOM())::INT      AS customer_id,
    UNIFORM(1, 50, RANDOM())::INT       AS product_id,
    ROUND(UNIFORM(5.0, 500.0, RANDOM()), 2) AS amount,
    DATEADD('day', -UNIFORM(0, 364, RANDOM()), CURRENT_DATE()) AS order_date,
    ...
FROM TABLE(GENERATOR(ROWCOUNT => 1000))
```

Every downstream model derives from this synthetic base — no external source tables, seeds, or data loading steps are needed.

---

## Running dbt Directly

```bash
cd dbt/snowflake_demo

# Parse the project and generate manifest.json
dbt parse --profiles-dir .

# Run all sequential models
dbt run --select path:models/sequential

# Run a specific model and its upstream dependencies
dbt run --select +seq_model_20_second_checkpoint
```

---

## Configuration

`dbt_project.yml` configures the sequential models block:

```yaml
models:
  snowflake_demo:
    sequential:
      +tags: ['sequential_models']
      +materialized: view
```

Individual checkpoint models override this with `{{ config(materialized='table') }}` in their SQL files.
