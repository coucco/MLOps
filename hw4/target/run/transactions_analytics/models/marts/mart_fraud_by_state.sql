
  
    
    
    
        


        
  

  insert into `analytics`.`mart_fraud_by_state`
        ("state", "transaction_count", "fraud_count", "fraud_rate", "unique_customers", "unique_merchants", "total_amount", "fraud_amount")select
    state,
    count() as transaction_count,
    countIf(is_fraud = 1) as fraud_count,
    fraud_count / transaction_count * 100 as fraud_rate,
    uniqExact(customer_name) as unique_customers,
    uniqExact(merchant) as unique_merchants,
    sum(amount) as total_amount,
    sumIf(amount, is_fraud = 1) as fraud_amount
from `analytics`.`stg_transactions`
group by state
  