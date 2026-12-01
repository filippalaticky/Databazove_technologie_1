select supplier_id, country as country_name
from {{ ref('stg_suppliers') }}
