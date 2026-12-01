-- Vizualizácia 3: počet hodnotení a priemerné hodnotenie podľa vekovej skupiny
-- (vek platný v čase hodnotenia – vďaka SCD2 v dim_users)
select
    u.age_group,
    count(*)                    as ratings_count,
    count(distinct u.user_id)   as users_count,
    round(avg(f.rating), 2)     as avg_rating
from {{ ref('fact_ratings') }} f
join {{ ref('dim_users') }} u on u.user_key = f.user_key
group by u.age_group
order by u.age_group
