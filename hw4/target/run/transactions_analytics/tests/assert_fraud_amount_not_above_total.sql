
    
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  select *
from `analytics`.`mart_fraud_by_state`
where fraud_amount > total_amount
  
  
    ) dbt_internal_test