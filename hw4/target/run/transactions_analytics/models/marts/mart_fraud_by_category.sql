
  
    
    
    
        


        
  

  insert into `analytics`.`mart_fraud_by_category`
        ("category", "transaction_count", "fraud_count", "fraud_rate", "total_amount", "fraud_amount")select
    category,
    count() as transaction_count,
    countIf(is_fraud = 1) as fraud_count,
    fraud_count / transaction_count * 100 as fraud_rate,
    sum(amount) as total_amount,
    sumIf(amount, is_fraud = 1) as fraud_amount
from `analytics`.`stg_transactions`
group by category
  