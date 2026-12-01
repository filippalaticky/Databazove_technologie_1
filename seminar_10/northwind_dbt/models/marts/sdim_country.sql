select
    row_number() over (order by country)::int as country_id,
    country as country_name
from (select distinct country from {{ ref('stg_customers') }} where country is not null) c
