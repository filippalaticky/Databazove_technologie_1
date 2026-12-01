select
    product_id,
    trim(product_name)      as product_name,
    trim(quantity_per_unit) as product_unit,
    unit_price,
    supplier_id,
    category_id
from {{ source('bronze', 'products') }}
