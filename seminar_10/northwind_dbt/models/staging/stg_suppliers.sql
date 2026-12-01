select
    supplier_id,
    trim(company_name) as supplier_name,
    trim(address)      as address,
    trim(city)         as city,
    trim(country)      as country
from {{ source('bronze', 'suppliers') }}
