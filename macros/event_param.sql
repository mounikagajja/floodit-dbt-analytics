{# Pulls one key out of the nested event_params array. type: string, int, or number #}
{% macro event_param(key, type='string') %}
    {%- if type == 'number' -%}
    (select coalesce(cast(value.int_value as float64), value.float_value, value.double_value)
     from unnest(event_params) where key = '{{ key }}' limit 1)
    {%- else -%}
    (select value.{{ type }}_value from unnest(event_params) where key = '{{ key }}' limit 1)
    {%- endif -%}
{% endmacro %}