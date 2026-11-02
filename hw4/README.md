## Архитектура

`transactions_db.transactions` -> `stg_transactions` -> 6 marts

Реализованы следующие модели

- `stg_transactions`
- `mart_daily_state_metrics`
- `mart_fraud_by_category`
- `mart_fraud_by_state`
- `mart_customer_risk_profile`
- `mart_hourly_fraud_pattern`
- `mart_merchant_analytics`

Staging-модель подготавливает исходные данные, а marts содержат агрегаты и аналитические показатели для дальнейшего использования

## Требования

- Python 3.12
- ClickHouse с доступной таблицей `transactions_db.transactions`
- dbt-core 1.12.5
- dbt-clickhouse 1.10.3

Версии зависимостей зафиксированы в `requirements.txt`

## Настройка окружения

Перейдите в директорию проекта и создайте виртуальное окружение

```bash
python3 -m venv .venv
source .venv/bin/activate
```

Установите зависимости

```bash
pip install -r requirements.txt
```

Создайте директорию для конфигурации dbt и скопируйте пример профиля

```bash
mkdir -p ~/.dbt
cp profiles.yml.example ~/.dbt/profiles.yml
chmod 600 ~/.dbt/profiles.yml
```

Проверьте настройки подключения в `~/.dbt/profiles.yml`

```yaml
transactions_analytics:
  target: dev
  outputs:
    dev:
      type: clickhouse
      schema: analytics
      host: localhost
      port: 8123
      user: default
      password: ""
      secure: false
      threads: 4
      connect_timeout: 10
      send_receive_timeout: 300
```

Параметры подключения по умолчанию

- host: `localhost`
- port: `8123`
- user: `default`
- password: пустой
- целевая база: `analytics`

Исходная таблица находится в базе `transactions_db`, а целевая база для моделей задаётся параметром `schema` в профиле

Если dbt запускается не на хосте, а в отдельном Docker-контейнере, вместо `localhost` необходимо указать имя ClickHouse-сервиса в общей Docker-сети

## Проверка подключения

Проверьте доступность ClickHouse

```bash
curl http://localhost:8123/ping
```

Ожидаем

```text
Ok.
```

Проверьте

```bash
dbt debug
```