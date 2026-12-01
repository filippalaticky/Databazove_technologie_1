select
    customer_id        as customer_code,
    trim(company_name) as customer_name,
    trim(address)      as address,
    trim(city)         as city,
    trim(country)      as country
from {{ source('bronze', 'customers') }}
