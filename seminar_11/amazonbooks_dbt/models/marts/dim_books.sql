-- Dimenzia kníh – SCD typ 1 (opravy názvu/autora/vydavateľa sa prepíšu,
-- história nemá analytický význam)
select
    row_number() over (order by isbn)::int  as book_key,
    isbn,
    title,
    author,
    release_year,
    publisher
from {{ ref('stg_books') }}
