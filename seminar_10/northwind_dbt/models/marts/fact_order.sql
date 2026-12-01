-- zrno: jedna položka objednávky (order_id + produkt)
select
    od.order_id,
    od.quantity::int                        as quantity,
    od.unit_price::decimal(10,2)            as product_price,
    to_char(o.order_date, 'YYYYMMDD')::int  as dim_date_date_id,
    od.product_id                           as dim_product_product_id,
    o.shipper_id                            as dim_shippers_shippers_id,
    o.employee_id                           as dim_employee_employee_id,
    dc.customers_id                         as dim_customers_customers_id
from {{ ref('stg_order_details') }} od
join {{ ref('stg_orders') }}        o  on o.order_id       = od.order_id
left join {{ ref('dim_customers') }} dc on dc.customer_code = o.customer_code
