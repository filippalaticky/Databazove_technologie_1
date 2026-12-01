-- Graf 1: vývoj tržieb a počtu objednávok po mesiacoch (čiarový graf)
select
    d.year || '-' || m.month              as year_month,
    d.year,
    m.month_name,
    count(distinct f.order_id)            as orders_count,
    sum(f.quantity * f.product_price)     as revenue
from {{ ref('fact_order') }} f
join {{ ref('dim_date') }}   d on d.date_id  = f.dim_date_date_id
join {{ ref('sdim_month') }} m on m.month_id = d.month
group by d.year, m.month, m.month_name
order by year_month
