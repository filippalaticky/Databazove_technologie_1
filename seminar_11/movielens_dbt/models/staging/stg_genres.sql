select
    id           as genre_id,
    trim(name)   as genre_name
from {{ source('bronze', 'genres') }}
