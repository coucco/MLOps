select *
from {{ ref('mart_fraud_by_state') }}
where fraud_amount > total_amount
