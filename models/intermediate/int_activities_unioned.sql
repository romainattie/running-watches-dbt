-- The only place that knows how many watches exist.
-- A third one means one staging model and one more line here.
select * from {{ ref('stg_garmin__activities') }}
union all by name
select * from {{ ref('stg_suunto__workouts') }}
