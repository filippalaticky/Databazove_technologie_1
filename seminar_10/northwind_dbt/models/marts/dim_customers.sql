select
    row_number() over (order by c.customer_code)::int as customers_id,
    c.customer_code,                                   -- pôvodné textové ID (ALFKI)
    c.customer_name,
    co.country_id as sdim_country_country_id,
    a.adress_id   as sdim_adress_adress_id,
    ci.city_id    as sdim_city_city_id
from {{ ref('stg_customers') }} c
left join {{ ref('sdim_country') }} co on co.country_name = c.country
left join {{ ref('sdim_adress') }}  a  on a.address       = c.address
left join {{ ref('sdim_city') }}    ci on ci.city_name    = c.city
