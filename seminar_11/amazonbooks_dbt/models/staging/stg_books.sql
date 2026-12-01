-- čistenie kníh: jednotné ISBN, oprava kódovania, neplatné roky -> NULL,
-- prázdne/zástupné hodnoty -> 'Unknown', odstránenie duplicít podľa ISBN
with cleaned as (
    select
        {{ clean_isbn('isbn') }}                                as isbn,
        nullif(nullif(trim(silver.fix_encoding(title)), ''), '#NÁZOV?')  as title,
        nullif(trim(silver.fix_encoding(author)), '')          as author,
        case when trim(release_year) ~ '^[0-9]{4}$'
              and trim(release_year)::int between 1000 and 2025
             then trim(release_year)::int end                   as release_year,
        nullif(trim(silver.fix_encoding(publisher)), '')       as publisher
    from {{ source('bronze', 'books') }}
),
dedup as (
    select *,
           row_number() over (partition by isbn order by title nulls last) as rn
    from cleaned
)
select
    isbn::varchar(30)                              as isbn,
    coalesce(title, 'Unknown')::varchar(255)       as title,
    coalesce(author, 'Unknown')::varchar(255)      as author,
    release_year,
    coalesce(publisher, 'Unknown')::varchar(255)   as publisher
from dedup
where rn = 1
