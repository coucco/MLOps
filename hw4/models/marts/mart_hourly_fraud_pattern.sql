select
    day_of_week,
    transaction_hour,
    count() as transaction_count,
    countIf(is_fraud = 1) as fraud_count,
    fraud_count / transaction_count * 100 as fraud_rate,
    avg(amount) as average_amount
from {{ ref('stg_transactions') }}
group by day_of_week, transaction_hour
