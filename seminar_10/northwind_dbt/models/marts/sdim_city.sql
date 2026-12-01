select
    row_number() over (order by city)::int as city_id,
    city as city_name
from (select distinct city from {{ ref('stg_customers') }} where city is not null) c
