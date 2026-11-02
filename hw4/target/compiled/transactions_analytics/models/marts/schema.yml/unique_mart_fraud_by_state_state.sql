
    
    

select
    state as unique_field,
    count(*) as n_records

from `analytics`.`mart_fraud_by_state`
where state is not null
group by state
having count(*) > 1


