
    
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    



select customer_name
from `analytics`.`mart_customer_risk_profile`
where customer_name is null



  
  
    ) dbt_internal_test