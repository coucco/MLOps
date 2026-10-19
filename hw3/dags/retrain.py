from datetime import datetime
from airflow import DAG
from airflow.operators.python import PythonOperator
from app.tasks import prepare_training_data, train_and_evaluate, publish_model

with DAG("retrain_model", start_date=datetime(2024, 1, 1), schedule="*/5 * * * *", catchup=False) as dag:
    prepare = PythonOperator(task_id="prepare_data", python_callable=prepare_training_data)
    train = PythonOperator(task_id="train_model", python_callable=train_and_evaluate)
    publish = PythonOperator(task_id="publish_model", python_callable=publish_model)
    prepare >> train >> publish
