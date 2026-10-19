from datetime import datetime
from airflow import DAG
from airflow.operators.python import PythonOperator
from app.tasks import run_data_quality

with DAG("data_quality", start_date=datetime(2024, 1, 1), schedule="0 */6 * * *", catchup=False) as dag:
    PythonOperator(task_id="check_data", python_callable=run_data_quality)
