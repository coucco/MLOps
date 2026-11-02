

  create or replace view `analytics`.`stg_transactions` 
  
    
  
  
    
    
  as (
    with source as (
    select *
    from `transactions_db`.`transactions`
),

renamed as (
    select
        toDateTime(transaction_time) as transaction_time,
        toDate(transaction_time) as transaction_date,
        toHour(transaction_time) as transaction_hour,
        toDayOfWeek(transaction_time) as day_of_week,
        toString(merch) as merchant,
        toString(cat_id) as category,
        toFloat64(amount) as amount,
        trim(concat(ifNull(name_1, ''), ' ', ifNull(name_2, ''))) as customer_name,
        upper(toString(gender)) as gender,
        upper(toString(us_state)) as state,
        toFloat64(lat) as customer_lat,
        toFloat64(lon) as customer_lon,
        toFloat64(merchant_lat) as merchant_lat,
        toFloat64(merchant_lon) as merchant_lon,
        toUInt8(target) as is_fraud,
        
    multiIf(
        toFloat64(amount) < 50, 'LOW',
        toFloat64(amount) < 200, 'MEDIUM',
        toFloat64(amount) < 500, 'HIGH',
        'VERY_HIGH'
    )
 as amount_bucket
    from source
)

select *
from renamed
where amount >= 0
    
  )
      
      
                    -- end_of_sql
                    
                    