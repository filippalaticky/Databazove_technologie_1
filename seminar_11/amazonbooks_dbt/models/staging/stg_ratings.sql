select
    {{ clean_isbn('isbn') }}::varchar(30)   as isbn,
    trim(user_id)::int                      as user_id,
    trim(rating)::numeric::smallint         as rating,
    trim(rated_at)::timestamp               as rated_at
from {{ source('bronze', 'ratings') }}
where trim(rating) ~ '^[0-9]+(\.[0-9]+)?$'
