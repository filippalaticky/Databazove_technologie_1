select
    id          as genre_movie_id,
    movie_id,
    genre_id
from {{ source('bronze', 'genres_movies') }}
