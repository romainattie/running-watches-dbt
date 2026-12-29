with source as (

    select * from {{ source('suunto', 'workouts') }}

)

select
    'suunto' as source,
    cast(id as varchar) as source_activity_id,
    cast(type as varchar) as source_type,
    cast(name as varchar) as activity_name,
    cast(start_date_local as timestamp) as started_at_local,
    cast(distance as double) as distance_m,
    cast(elapsed_time as double) as duration_s,
    cast(total_elevation_gain as double) as elevation_gain_m,
    cast(average_heartrate as integer) as avg_hr,
    cast(max_heartrate as integer) as max_hr,
    -- Suunto counts one foot only: twice as many steps in reality.
    cast(average_cadence as double) * 2 as cadence_spm,
    cast(average_stride as double) as stride_m,
    -- DuckDB lists start at 1.
    cast(hr_zone_times[1] as integer) as hr_zone_1_s,
    cast(hr_zone_times[2] as integer) as hr_zone_2_s,
    cast(hr_zone_times[3] as integer) as hr_zone_3_s,
    cast(hr_zone_times[4] as integer) as hr_zone_4_s,
    cast(hr_zone_times[5] as integer) as hr_zone_5_s
from source
