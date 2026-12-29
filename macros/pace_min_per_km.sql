{#- Pace in decimal minutes per kilometre. Null when there is no distance, never a division by zero. -#}
{% macro pace_min_per_km(duration_s, distance_m) -%}
    round({{ duration_s }} / 60.0 / nullif({{ distance_m }} / 1000.0, 0), 2)
{%- endmacro %}
