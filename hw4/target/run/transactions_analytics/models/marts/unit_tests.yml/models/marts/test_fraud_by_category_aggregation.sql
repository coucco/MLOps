-- Build actual result given inputs
with dbt_internal_unit_test_actual as (
  select
    "category","transaction_count","fraud_count","fraud_rate","total_amount","fraud_amount", 'actual' as "actual_or_expected"
  from (
    with __dbt__cte__stg_transactions as (

-- Fixture for stg_transactions
select CAST(defaultValueOfTypeName('DateTime') AS DateTime) as "transaction_time", CAST(defaultValueOfTypeName('Date') AS Date) as "transaction_date", CAST(defaultValueOfTypeName('UInt8') AS UInt8) as "transaction_hour", CAST(defaultValueOfTypeName('UInt8') AS UInt8) as "day_of_week", CAST(defaultValueOfTypeName('String') AS String) as "merchant", CAST('food' AS String) as "category", CAST(10.0 AS Float64) as "amount", CAST(defaultValueOfTypeName('String') AS String) as "customer_name", CAST(defaultValueOfTypeName('String') AS String) as "gender", CAST(defaultValueOfTypeName('String') AS String) as "state", CAST(defaultValueOfTypeName('Float64') AS Float64) as "customer_lat", CAST(defaultValueOfTypeName('Float64') AS Float64) as "customer_lon", CAST(defaultValueOfTypeName('Float64') AS Float64) as "merchant_lat", CAST(defaultValueOfTypeName('Float64') AS Float64) as "merchant_lon", CAST(0 AS UInt8) as "is_fraud", CAST(defaultValueOfTypeName('String') AS String) as "amount_bucket"
union all
select CAST(defaultValueOfTypeName('DateTime') AS DateTime) as "transaction_time", CAST(defaultValueOfTypeName('Date') AS Date) as "transaction_date", CAST(defaultValueOfTypeName('UInt8') AS UInt8) as "transaction_hour", CAST(defaultValueOfTypeName('UInt8') AS UInt8) as "day_of_week", CAST(defaultValueOfTypeName('String') AS String) as "merchant", CAST('food' AS String) as "category", CAST(20.0 AS Float64) as "amount", CAST(defaultValueOfTypeName('String') AS String) as "customer_name", CAST(defaultValueOfTypeName('String') AS String) as "gender", CAST(defaultValueOfTypeName('String') AS String) as "state", CAST(defaultValueOfTypeName('Float64') AS Float64) as "customer_lat", CAST(defaultValueOfTypeName('Float64') AS Float64) as "customer_lon", CAST(defaultValueOfTypeName('Float64') AS Float64) as "merchant_lat", CAST(defaultValueOfTypeName('Float64') AS Float64) as "merchant_lon", CAST(1 AS UInt8) as "is_fraud", CAST(defaultValueOfTypeName('String') AS String) as "amount_bucket"
union all
select CAST(defaultValueOfTypeName('DateTime') AS DateTime) as "transaction_time", CAST(defaultValueOfTypeName('Date') AS Date) as "transaction_date", CAST(defaultValueOfTypeName('UInt8') AS UInt8) as "transaction_hour", CAST(defaultValueOfTypeName('UInt8') AS UInt8) as "day_of_week", CAST(defaultValueOfTypeName('String') AS String) as "merchant", CAST('travel' AS String) as "category", CAST(30.0 AS Float64) as "amount", CAST(defaultValueOfTypeName('String') AS String) as "customer_name", CAST(defaultValueOfTypeName('String') AS String) as "gender", CAST(defaultValueOfTypeName('String') AS String) as "state", CAST(defaultValueOfTypeName('Float64') AS Float64) as "customer_lat", CAST(defaultValueOfTypeName('Float64') AS Float64) as "customer_lon", CAST(defaultValueOfTypeName('Float64') AS Float64) as "merchant_lat", CAST(defaultValueOfTypeName('Float64') AS Float64) as "merchant_lon", CAST(0 AS UInt8) as "is_fraud", CAST(defaultValueOfTypeName('String') AS String) as "amount_bucket"
) select
    category,
    count() as transaction_count,
    countIf(is_fraud = 1) as fraud_count,
    fraud_count / transaction_count * 100 as fraud_rate,
    sum(amount) as total_amount,
    sumIf(amount, is_fraud = 1) as fraud_amount
from `__dbt__cte__stg_transactions`
group by category
  ) _dbt_internal_unit_test_actual
),
-- Build expected result
dbt_internal_unit_test_expected as (
  select
    "category", "transaction_count", "fraud_count", "fraud_rate", "total_amount", "fraud_amount", 'expected' as "actual_or_expected"
  from (
    select CAST('food' AS String) as "category", CAST(2 AS UInt64) as "transaction_count", CAST(1 AS UInt64) as "fraud_count", CAST(50.0 AS Float64) as "fraud_rate", CAST(30.0 AS Float64) as "total_amount", CAST(20.0 AS Float64) as "fraud_amount"
union all
select CAST('travel' AS String) as "category", CAST(1 AS UInt64) as "transaction_count", CAST(0 AS UInt64) as "fraud_count", CAST(0.0 AS Float64) as "fraud_rate", CAST(30.0 AS Float64) as "total_amount", CAST(0.0 AS Float64) as "fraud_amount"
  ) _dbt_internal_unit_test_expected
)
-- Union actual and expected results
select * from dbt_internal_unit_test_actual
union all
select * from dbt_internal_unit_test_expected