-- Catches a unit mistake: metres read as kilometres, one foot instead of two, centimetres instead of metres.
select *
from {{ ref('fct_activities') }}
where
    is_run
    and (
        pace_min_per_km is null
        or pace_min_per_km not between 2.5 and 12
        or cadence_spm not between 120 and 220
        or stride_m not between 0.5 and 2
        or avg_hr > max_hr
    )
