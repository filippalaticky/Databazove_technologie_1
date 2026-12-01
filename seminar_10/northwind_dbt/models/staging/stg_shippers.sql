select
    shipper_id,
    trim(company_name) as shipper_name
from {{ source('bronze', 'shippers') }}
