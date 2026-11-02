{% macro amount_bucket(column_name) %}
    multiIf(
        {{ column_name }} < 50, 'LOW',
        {{ column_name }} < 200, 'MEDIUM',
        {{ column_name }} < 500, 'HIGH',
        'VERY_HIGH'
    )
{% endmacro %}
