-- Vizualizácia 2: top 10 vydavateľov podľa počtu hodnotení
select
    b.publisher,
    count(*)                      as ratings_count,
    count(distinct b.book_key)    as books_count,
    round(avg(f.rating), 2)       as avg_rating
from {{ ref('fact_ratings') }} f
join {{ ref('dim_books') }} b on b.book_key = f.book_key
where b.publisher <> 'Unknown'
group by b.publisher
order by ratings_count desc
limit 10
