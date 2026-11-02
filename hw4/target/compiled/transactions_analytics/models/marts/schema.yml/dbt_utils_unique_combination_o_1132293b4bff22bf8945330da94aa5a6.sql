





with validation_errors as (

    select
        transaction_date, state
    from `analytics`.`mart_daily_state_metrics`
    group by transaction_date, state
    having count(*) > 1

)

select *
from validation_errors


