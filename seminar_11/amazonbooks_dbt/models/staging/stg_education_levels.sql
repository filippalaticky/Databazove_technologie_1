select
    trim(education_id)::int   as education_id,
    trim(name)::varchar(45)   as education_name
from {{ source('bronze', 'education_levels') }}
