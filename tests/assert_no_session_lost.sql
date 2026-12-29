-- As many sessions in the final table as in the two raw files.
with raw_sessions as (

    select
        (select count(*) from {{ source('garmin', 'activities') }})
        + (select count(*) from {{ source('suunto', 'workouts') }}) as sessions

),

final_sessions as (

    select count(*) as sessions from {{ ref('fct_activities') }}

)

select
    raw_sessions.sessions as raw_count,
    final_sessions.sessions as final_count
from raw_sessions
cross join final_sessions
where raw_sessions.sessions != final_sessions.sessions
