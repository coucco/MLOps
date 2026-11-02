
    
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    



select merchant
from `analytics`.`stg_transactions`
where merchant is null



  
  
    ) dbt_internal_test