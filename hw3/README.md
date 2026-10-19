## Структура

- `app/scoring.py` - Kafka consumer и scoring
- `app/tasks.py` - функции задач обучения, публикации, месячной витрины и DQ
- `dags/` - три DAG с отдельными задачами
- `data/train.csv` - размеченный датасет
- `models/` - production-модель и метрики
- `reports/` - HTML DQ-отчёт

## Данные

Положите `train.csv` в `data/train.csv`. Обязательные поля: `transaction_time`, `amount`, `cat_id`, `us_state`, `target`
Препроцессинг мой

## Запуск

```bash
mkdir -p data models reports state
cp /path/to/train.csv data/train.csv
docker compose up -d --build
```

Airflow UI: http://localhost:8080 (admin / admin)

В UI включите DAG `retrain_model`, `append_monthly_data`, `data_quality`. `retrain_model`
## Проверка

1. После успешного `retrain_model` проверьте `models/model.joblib`, `models/version.txt`, `models/production.json`
2. Отправьте JSON-транзакцию в Kafka topic `transactions` с полями, использованными при обучении Scoring публикует ответ в `transactions_scored`
3. Пример отправки: `docker compose exec kafka /opt/kafka/bin/kafka-console-producer.sh --bootstrap-server kafka:9092 --topic transactions`
4. Чтение результата: `docker compose exec kafka /opt/kafka/bin/kafka-console-consumer.sh --bootstrap-server kafka:9092 --topic transactions_scored --from-beginning`
5. HTML-отчёт: `reports/data_quality.html`

## Витрина

`append_monthly_data` берёт до 100 000 строк, сдвигает `transaction_time` на следующий календарный месяц и добавляет батч в `data/mart.csv`. Хранится глубина 36 месяцев