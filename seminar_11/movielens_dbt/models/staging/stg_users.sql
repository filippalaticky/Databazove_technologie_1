select
    id                  as user_id,
    age,
    upper(trim(gender)) as gender,
    occupation_id,
    trim(zip_code)      as zip_code
from {{ source('bronze', 'users') }}
