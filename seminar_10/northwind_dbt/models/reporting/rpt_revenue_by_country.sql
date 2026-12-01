-- Graf 3: top 10 krajín zákazníkov podľa tržieb (horizontálny stĺpcový graf)
select
    co.country_name,
    count(distinct f.order_id)            as orders_count,
    sum(f.quantity * f.product_price)     as revenue
from {{ ref('fact_order') }} f
join {{ ref('dim_customers') }} cu on cu.customers_id = f.dim_customers_customers_id
join {{ ref('sdim_country') }}  co on co.country_id   = cu.sdim_country_country_id
group by co.country_name
order by revenue desc
limit 10
