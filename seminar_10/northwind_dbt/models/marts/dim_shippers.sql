select
    shipper_id as shippers_id,
    shipper_name
from {{ ref('stg_shippers') }}
