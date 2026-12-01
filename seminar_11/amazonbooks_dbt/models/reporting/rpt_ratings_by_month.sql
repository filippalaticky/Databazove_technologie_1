-- Vizualizácia 1: počet hodnotení a priemerné hodnotenie po mesiacoch
select
    d.year,
    d.month,
    d.year || '-' || lpad(d.month::text, 2, '0')  as year_month,
    count(*)                                      as ratings_count,
    round(avg(f.rating), 2)                       as avg_rating
from {{ ref('fact_ratings') }} f
join {{ ref('dim_date') }} d on d.date_id = f.date_id
group by d.year, d.month
order by d.year, d.month
