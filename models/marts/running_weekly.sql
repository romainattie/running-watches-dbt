with runs as (

    select * from {{ ref('fct_activities') }}
    where is_run

),

weeks as (

    -- Every week between the first and the last run, even those without any session.
    select cast(unnest(generate_series(min(week_start), max(week_start), interval 7 day)) as date) as week_start
    from runs

),

weekly as (

    select
        week_start,
        count(*) as runs,
        count(distinct source) as watches,
        sum(distance_m) as distance_m,
        sum(duration_s) as duration_s,
        sum(hr_zone_1_s + hr_zone_2_s) as easy_s,
        sum(hr_zone_1_s + hr_zone_2_s + hr_zone_3_s + hr_zone_4_s + hr_zone_5_s) as hr_s
    from runs
    group by week_start

)

select
    weeks.week_start,
    coalesce(weekly.runs, 0) as runs,
    coalesce(weekly.watches, 0) as watches,
    round(coalesce(weekly.distance_m, 0) / 1000, 1) as distance_km,
    round(coalesce(weekly.duration_s, 0) / 60, 0) as duration_min,
    -- Total time over total distance. The average of the paces would give short runs too much weight.
    {{ pace_min_per_km('weekly.duration_s', 'weekly.distance_m') }} as pace_min_per_km,
    round(weekly.easy_s / nullif(weekly.hr_s, 0), 2) as easy_share,
    round(
        avg(coalesce(weekly.distance_m, 0)) over (
            order by weeks.week_start
            rows between 3 preceding and current row
        ) / 1000, 1
    ) as distance_km_4w_avg
from weeks
left join weekly on weeks.week_start = weekly.week_start
