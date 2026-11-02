





with validation_errors as (

    select
        customer_name
    from `analytics`.`mart_customer_risk_profile`
    group by customer_name
    having count(*) > 1

)

select *
from validation_errors


