
  
    
    
    
        


        
  

  insert into `analytics`.`mart_daily_state_metrics`
        ("transaction_date", "state", "transaction_count", "total_amount", "average_amount", "amount_p95", "large_transaction_share")select
    transaction_date,
    state,
    count() as transaction_count,
    sum(amount) as total_amount,
    avg(amount) as average_amount,
    quantileExact(0.95)(amount) as amount_p95,
    countIf(amount_bucket in ('HIGH', 'VERY_HIGH')) / count() * 100 as large_transaction_share
from `analytics`.`stg_transactions`
group by transaction_date, state
  