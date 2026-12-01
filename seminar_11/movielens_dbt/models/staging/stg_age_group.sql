select
    id           as age_id,
    trim(name)   as age_group_name
from {{ source('bronze', 'age_group') }}
