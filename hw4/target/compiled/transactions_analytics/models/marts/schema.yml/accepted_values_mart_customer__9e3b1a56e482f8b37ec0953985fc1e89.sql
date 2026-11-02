
    
    

with all_values as (

    select
        risk_level as value_field,
        count(*) as n_records

    from `analytics`.`mart_customer_risk_profile`
    group by risk_level

)

select *
from all_values
where value_field not in (
    'HIGH','MEDIUM','LOW'
)


