select
    order_id,
    product_id,
    unit_price,
    quantity,
    discount
from {{ source('bronze', 'order_details') }}
