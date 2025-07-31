-- Macro to test if a column has a minimum number of distinct values
-- Usage: {{ test_min_distinct_values('column_name', 5) }}

{% macro test_min_distinct_values(model, column_name, min_values) %}

    SELECT COUNT(*) as failure_count
    FROM (
        SELECT COUNT(DISTINCT {{ column_name }}) as distinct_count
        FROM {{ model }}
    ) 
    WHERE distinct_count < {{ min_values }}

{% endmacro %}
