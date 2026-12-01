select
    id                  as movie_id,
    trim(title)         as title,
    release_year
from {{ source('bronze', 'movies') }}
