# Cosmos Execution Modes Demo

A hands-on reference project demonstrating the difference between **WATCHER** and **LOCAL** execution modes in [Astronomer Cosmos](https://astronomer.github.io/astronomer-cosmos/), using Apache Airflow, dbt, and Snowflake.

Both DAGs run the exact same 50-model dbt pipeline — the only difference is the execution mode — making it a direct, apples-to-apples comparison.

---

## What This Demonstrates

### LOCAL Execution Mode (`dbt_local_mode_dag`)

Each dbt model becomes a **separate Airflow task**. You get the full task graph in the Airflow UI, individual task logs per model, and granular retry control at the model level.

```
raw_data → data_validation → data_enrichment → ... → final_output
  [task]       [task]             [task]                  [task]
```

- Full dependency graph visible in Airflow
- Each task has its own logs, state, and retry history
- Higher Airflow scheduler overhead for large model counts

### WATCHER Execution Mode (`dbt_watcher_mode_dag`)

A **single producer task** runs the entire dbt pipeline. For each model, a lightweight **sensor task** monitors progress via XCom. This dramatically reduces Airflow scheduling overhead for large dbt projects.

```
[DbtProducerWatcherOperator] ── runs all 50 models ──>
     |
     v XCom signals
[sensor: raw_data]  [sensor: data_validation]  ...  [sensor: final_output]
```

Key behaviors to understand:
- **All dbt logs are in the producer task only.** Sensor tasks contain no dbt output — they only poll XCom. If a model fails, check the producer task logs.
- The producer task enforces `retries=0` internally. Never clear/retry individual sensor tasks within a failed run — the producer has already finished and will not re-run models.
- Sensors run in **deferrable mode** by default (`deferrable=True`), offloading polling to the Triggerer and freeing worker slots.
- Uses `InvocationMode.DBT_RUNNER` for real-time `NodeFinished` XCom events (faster than `SUBPROCESS`).

---

## Project Structure

```
cosmos-execution-modes-demo/
├── dags/
│   ├── dbt_local_mode_dag.py       # LOCAL execution mode DAG
│   └── dbt_watcher_mode_dag.py     # WATCHER execution mode DAG
├── dbt/snowflake_demo/
│   ├── models/
│   │   └── sequential/             # 50-model linear pipeline
│   ├── dbt_project.yml
│   └── README.md                   # dbt project details
├── .github/workflows/main.yml      # CI/CD: regenerates manifest.json on deploy
├── Dockerfile
├── requirements.txt
└── packages.txt
```

---

## Prerequisites

- [Astronomer CLI](https://docs.astronomer.io/astro/cli/install-cli) (for local development)
- Docker
- A Snowflake account with an active warehouse

---

## Snowflake Setup

No source tables are required. All 50 dbt models generate synthetic data using Snowflake's native `TABLE(GENERATOR(ROWCOUNT => 1000))` function, so the pipeline runs entirely self-contained.

You only need:

1. A Snowflake **database** and **schema** where dbt can write (e.g., `SAMPLE_DB.ANALYTICS`)
2. A Snowflake **warehouse** with compute
3. A Snowflake **user** with `CREATE TABLE` and `CREATE VIEW` privileges on that schema

Configure these as an Airflow Snowflake connection named `sample_connection` (Admin > Connections in the Airflow UI):

| Field | Value |
|---|---|
| Connection Type | Snowflake |
| Account | `<your-account-identifier>` |
| Login | `<your-username>` |
| Password | `<your-password>` |
| Database | `SAMPLE_DB` (or your preferred database) |
| Schema | `ANALYTICS` |
| Warehouse | `<your-warehouse>` |

---

## Running Locally

```bash
# Start Airflow locally with the Astronomer CLI
astro dev start

# Open the Airflow UI at http://localhost:8080
# Default credentials: admin / admin
```

Enable and trigger either DAG from the UI:
- `dbt_local_mode_dag`
- `dbt_watcher_mode_dag`

On first run, generate `manifest.json` manually if not deploying via CI/CD:

```bash
cd dbt/snowflake_demo
dbt parse --profiles-dir .
```

---

## Key Implementation Decisions

### `LoadMode.DBT_MANIFEST`
Both DAGs use a pre-generated `manifest.json` rather than running `dbt ls` at DAG parse time. This avoids connecting to Snowflake on every Airflow scheduler cycle and makes DAG parsing fast and reliable.

### `InvocationMode.DBT_RUNNER`
Uses dbt's Python API instead of spawning subprocesses. This is faster and enables real-time `NodeFinished` events that WATCHER mode sensors rely on via XCom.

### `install_dbt_deps=False`
dbt dependencies are pre-installed in the Docker image. Skipping `dbt deps` at runtime avoids redundant network calls on every DAG run.

### `pendulum.datetime` for `start_date`
Timezone-aware datetime — required best practice for Airflow DAGs.

### `default_args={"retries": 0}` (WATCHER DAG)
Prevents sensor tasks from retrying, which would trigger a fallback where each sensor independently runs its model via `dbt run --select <model>`, bypassing the watcher pattern entirely.

---

## CI/CD

The `.github/workflows/main.yml` pipeline runs on every push to `main`:

1. Generates `dbt/snowflake_demo/target/manifest.json` via `dbt parse` using a dummy `profiles.yml` (no live Snowflake connection needed for parsing)
2. Verifies the manifest was created successfully
3. Deploys to Astronomer via `astronomer/deploy-action`

This ensures `manifest.json` is always up to date when the DAGs are deployed, without requiring Snowflake access in CI.

To use this pipeline with your own Astronomer deployment, add these secrets to your GitHub repository:
- `ASTRONOMER_KEY_ID`
- `ASTRONOMER_KEY_SECRET`

---

## Further Reading

- [Astronomer Cosmos Documentation](https://astronomer.github.io/astronomer-cosmos/)
- [Cosmos Execution Modes](https://astronomer.github.io/astronomer-cosmos/getting_started/execution-modes.html)
- [Cosmos WATCHER Mode](https://astronomer.github.io/astronomer-cosmos/getting_started/watcher.html)
- [Astronomer Cosmos GitHub](https://github.com/astronomer/astronomer-cosmos)

<!-- IDE-SYNC-TEST: this commit was made on main from GitHub -->
