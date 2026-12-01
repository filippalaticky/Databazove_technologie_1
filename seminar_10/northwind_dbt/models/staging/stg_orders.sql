select
    order_id,
    customer_id as customer_code,
    employee_id,
    ship_via    as shipper_id,
    order_date
from {{ source('bronze', 'orders') }}
