
    
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    

select
    merchant as unique_field,
    count(*) as n_records

from `analytics`.`mart_merchant_analytics`
where merchant is not null
group by merchant
having count(*) > 1



  
  
    ) dbt_internal_test