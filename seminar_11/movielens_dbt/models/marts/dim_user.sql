select
    u.user_id,
    u.gender,
    u.age,
    a.age_group_name   as age_group,
    o.occupation_name  as occupation,
    u.zip_code
from {{ ref('stg_users') }} u
left join {{ ref('stg_age_group') }}   a on a.age_id        = u.age
left join {{ ref('stg_occupations') }} o on o.occupation_id = u.occupation_id
