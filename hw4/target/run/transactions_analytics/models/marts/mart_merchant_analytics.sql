
  
    
    
    
        


        
  

  insert into `analytics`.`mart_merchant_analytics`
        ("merchant", "transaction_count", "turnover", "fraud_count", "fraud_rate", "is_suspicious")select
    merchant,
    count() as transaction_count,
    sum(amount) as turnover,
    countIf(is_fraud = 1) as fraud_count,
    fraud_count / transaction_count * 100 as fraud_rate,
    fraud_rate >= 10 and fraud_count >= 3 as is_suspicious
from `analytics`.`stg_transactions`
group by merchant
  