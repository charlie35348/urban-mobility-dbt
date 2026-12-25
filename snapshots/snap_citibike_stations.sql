{% snapshot snap_citibike_stations %}
{{
    config(
        target_schema='urban_mobility',
        strategy='check',
        unique_key='station_id',
        check_cols=['station_name']
    )
}}
select station_id, station_name
from {{ ref('dim_citibike_stations') }}
{% endsnapshot %}