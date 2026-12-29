with source as (

    select * from {{ source('garmin', 'activities') }}

)

select
    'garmin' as source,
    cast("activityId" as varchar) as source_activity_id,
    cast("activityType"."typeKey" as varchar) as source_type,
    cast("activityName" as varchar) as activity_name,
    cast("startTimeLocal" as timestamp) as started_at_local,
    cast(distance as double) as distance_m,
    cast(duration as double) as duration_s,
    cast("elevationGain" as double) as elevation_gain_m,
    cast("averageHR" as integer) as avg_hr,
    cast("maxHR" as integer) as max_hr,
    cast("averageRunningCadenceInStepsPerMinute" as double) as cadence_spm,
    -- Garmin gives the stride in centimetres.
    cast("avgStrideLength" as double) / 100 as stride_m,
    cast("hrTimeInZone_1" as integer) as hr_zone_1_s,
    cast("hrTimeInZone_2" as integer) as hr_zone_2_s,
    cast("hrTimeInZone_3" as integer) as hr_zone_3_s,
    cast("hrTimeInZone_4" as integer) as hr_zone_4_s,
    cast("hrTimeInZone_5" as integer) as hr_zone_5_s
from source
