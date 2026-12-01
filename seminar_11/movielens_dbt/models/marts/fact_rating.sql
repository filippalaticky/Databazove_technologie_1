-- zrno: jedno hodnotenie filmu používateľom
select
    r.rating_id,
    r.user_id,
    r.movie_id,
    to_char(r.rated_at, 'YYYYMMDD')::int                                    as date_id,
    (extract(hour from r.rated_at) * 100 + extract(minute from r.rated_at))::int as time_id,
    r.rating,
    r.rated_at
from {{ ref('stg_ratings') }} r
