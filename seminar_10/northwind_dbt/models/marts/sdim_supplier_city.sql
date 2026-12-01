select supplier_id, city as city_name
from {{ ref('stg_suppliers') }}
