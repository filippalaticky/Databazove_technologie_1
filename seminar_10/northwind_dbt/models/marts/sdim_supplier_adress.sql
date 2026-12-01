select supplier_id, address
from {{ ref('stg_suppliers') }}
