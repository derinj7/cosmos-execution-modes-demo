from pendulum import datetime

from cosmos import DbtDag, ProjectConfig, ProfileConfig, ExecutionConfig, RenderConfig
from cosmos.constants import ExecutionMode, InvocationMode, LoadMode
from cosmos.profiles import SnowflakeUserPasswordProfileMapping

profile_config = ProfileConfig(
    profile_name="snowflake_demo",
    target_name="dev",
    profile_mapping=SnowflakeUserPasswordProfileMapping(
        conn_id="sample_connection",
        profile_args={
            "schema": "ANALYTICS",
            "threads": 4,
        },
    ),
)

project_config = ProjectConfig(
    dbt_project_path="/usr/local/airflow/dbt/snowflake_demo",
    manifest_path="/usr/local/airflow/dbt/snowflake_demo/target/manifest.json",
    install_dbt_deps=False,
)

execution_config = ExecutionConfig(
    execution_mode=ExecutionMode.WATCHER,
    invocation_mode=InvocationMode.DBT_RUNNER,
)

render_config = RenderConfig(
    load_method=LoadMode.DBT_MANIFEST,
    select=["path:models/sequential"],
)

dbt_watcher_mode_dag = DbtDag(
    dag_id="dbt_watcher_mode_dag",
    project_config=project_config,
    profile_config=profile_config,
    execution_config=execution_config,
    render_config=render_config,
    schedule="@daily",
    start_date=datetime(2024, 1, 1),
    catchup=False,
    tags=["dbt", "cosmos", "snowflake", "watcher"],
    description=(
        "Runs the sequential dbt models using WATCHER execution mode. "
        "A single producer task runs all models via dbt runner; sensor tasks monitor "
        "individual model progress, reducing DAG parse and scheduling overhead."
    ),
)
