
  
    
    
    
        


        
  

  insert into `analytics`.`mart_customer_risk_profile`
        ("customer_name", "transaction_count", "fraud_count", "fraud_rate", "average_amount", "total_amount", "risk_level")select
    customer_name,
    count() as transaction_count,
    countIf(is_fraud = 1) as fraud_count,
    fraud_count / transaction_count * 100 as fraud_rate,
    avg(amount) as average_amount,
    sum(amount) as total_amount,
    multiIf(fraud_rate >= 20, 'HIGH', fraud_rate >= 5, 'MEDIUM', 'LOW') as risk_level
from `analytics`.`stg_transactions`
group by customer_name
  