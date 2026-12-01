-- Graf 2: tržby podľa kategórie produktu (stĺpcový graf)
select
    c.category_name,
    sum(f.quantity)                       as units_sold,
    sum(f.quantity * f.product_price)     as revenue
from {{ ref('fact_order') }} f
join {{ ref('dim_product') }}   p on p.product_id  = f.dim_product_product_id
join {{ ref('sdim_category') }} c on c.category_id = p.sdim_category_category_id
group by c.category_name
order by revenue desc
