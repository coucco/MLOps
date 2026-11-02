
    
    

select
    merchant as unique_field,
    count(*) as n_records

from `analytics`.`mart_merchant_analytics`
where merchant is not null
group by merchant
having count(*) > 1


