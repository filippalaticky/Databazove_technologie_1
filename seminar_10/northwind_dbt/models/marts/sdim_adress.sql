select
    row_number() over (order by address)::int as adress_id,
    address
from (select distinct address from {{ ref('stg_customers') }} where address is not null) a
