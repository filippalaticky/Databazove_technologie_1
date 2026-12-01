-- Dátumová dimenzia – súvislý kalendár pre obdobie hodnotení (SCD typ 0)
with bounds as (
    select min(rated_at)::date as d_from, max(rated_at)::date as d_to
    from {{ ref('stg_ratings') }}
)
select
    to_char(d, 'YYYYMMDD')::int          as date_id,
    d::date                              as full_date,
    extract(day from d)::int             as day,
    extract(isodow from d)::int          as day_of_week,
    trim(to_char(d, 'Day'))              as day_name,
    extract(week from d)::int            as week,
    extract(month from d)::int           as month,
    trim(to_char(d, 'Month'))            as month_name,
    extract(quarter from d)::int         as quarter,
    extract(year from d)::int            as year
from bounds, generate_series(d_from, d_to, interval '1 day') as g(d)
