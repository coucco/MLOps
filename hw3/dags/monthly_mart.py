from datetime import datetime
from airflow import DAG
from airflow.operators.python import PythonOperator
from app.tasks import append_month

with DAG("append_monthly_data", start_date=datetime(2024, 1, 1), schedule="0 0 1 * *", catchup=False) as dag:
    PythonOperator(task_id="append_month", python_callable=append_month)
