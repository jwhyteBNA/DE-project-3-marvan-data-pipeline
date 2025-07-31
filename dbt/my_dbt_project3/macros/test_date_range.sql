-- Macro to test if dates fall within an expected range
-- Usage: {{ test_date_range('date_column', '2020-01-01', '2025-12-31') }}

{% macro test_date_range(model, column_name, start_date, end_date) %}

    SELECT COUNT(*) as failure_count
    FROM {{ model }}
    WHERE {{ column_name }} < '{{ start_date }}'
       OR {{ column_name }} > '{{ end_date }}'
       OR {{ column_name }} IS NULL

{% endmacro %}
