from airflow.providers.snowflake.operators.snowflake import SQLExecuteQueryOperator
from airflow.sdk import DAG
from pendulum import datetime

with DAG(
    dag_id="check_snowflake_connection",
    schedule=None,
    start_date=datetime(2024, 1, 1),
    catchup=False,
    tags=["snowflake", "connection-check"],
    default_args={"retries": 0},
    description="Verifies the sample_connection Snowflake connection by running SELECT 1.",
):
    SQLExecuteQueryOperator(
        task_id="check_connection",
        conn_id="sample_connection",
        sql="SELECT 1",
    )
