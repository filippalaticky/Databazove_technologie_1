select
    product_id,
    product_name,
    product_unit,
    category_id as sdim_category_category_id,
    supplier_id as sdim_suppliers_suppliers_id,
    supplier_id as sdim_adress_supplier_id,
    supplier_id as sdim_country_supplier_id,
    supplier_id as sdim_city_supplier_id
from {{ ref('stg_products') }}
