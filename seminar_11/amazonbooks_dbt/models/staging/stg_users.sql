select
    trim(user_id)::int                  as user_id,
    trim(f_name)::varchar(45)           as f_name,
    trim(l_name)::varchar(45)           as l_name,
    case when trim(age) ~ '^[0-9]+$'
         then trim(age)::int end        as age,
    initcap(trim(gender))::varchar(10)  as gender,
    trim(occupation_id)::int            as occupation_id,
    trim(education_id)::int             as education_id
from {{ source('bronze', 'users') }}
where trim(user_id) ~ '^[0-9]+$'
