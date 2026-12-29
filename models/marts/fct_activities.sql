with activities as (

    select * from {{ ref('int_activities_unioned') }}

),

activity_types as (

    select * from {{ ref('activity_types') }}

)

select
    activities.source || '-' || activities.source_activity_id as activity_key,
    activities.source,
    -- An unknown sport stays null here: the not_null test turns it into a visible failure.
    activity_types.activity_type,
    activity_types.is_run,
    activities.activity_name,
    activities.started_at_local,
    cast(activities.started_at_local as date) as activity_date,
    cast(date_trunc('week', activities.started_at_local) as date) as week_start,
    activities.distance_m,
    activities.duration_s,
    round(activities.distance_m / 1000, 2) as distance_km,
    round(activities.duration_s / 60, 1) as duration_min,
    case when activity_types.is_run then {{ pace_min_per_km('activities.duration_s', 'activities.distance_m') }} end
        as pace_min_per_km,
    activities.elevation_gain_m,
    activities.avg_hr,
    activities.max_hr,
    round(activities.cadence_spm, 1) as cadence_spm,
    round(activities.stride_m, 2) as stride_m,
    activities.hr_zone_1_s,
    activities.hr_zone_2_s,
    activities.hr_zone_3_s,
    activities.hr_zone_4_s,
    activities.hr_zone_5_s
from activities
left join activity_types
    on
        activities.source = activity_types.source
        and activities.source_type = activity_types.source_type
