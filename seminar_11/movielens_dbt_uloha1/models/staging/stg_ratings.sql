select
    id          as rating_id,
    user_id,
    movie_id,
    rating,
    rated_at
from {{ source('bronze', 'ratings') }}
