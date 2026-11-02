
    
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  select *
from `analytics`.`mart_fraud_by_category`
where fraud_rate < 0 or fraud_rate > 100
  
  
    ) dbt_internal_test