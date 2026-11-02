
    
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    



select merchant
from `analytics`.`mart_merchant_analytics`
where merchant is null



  
  
    ) dbt_internal_test