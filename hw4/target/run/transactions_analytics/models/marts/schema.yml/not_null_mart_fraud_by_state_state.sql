
    
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    



select state
from `analytics`.`mart_fraud_by_state`
where state is null



  
  
    ) dbt_internal_test