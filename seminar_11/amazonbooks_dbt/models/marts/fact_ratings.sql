-- Faktová tabuľka – zrno: jedno hodnotenie knihy používateľom.
-- Používateľ sa napája na verziu platnú v čase hodnotenia (SCD2).
select
    row_number() over (order by r.rated_at, r.user_id, r.isbn)::int  as rating_id,
    to_char(r.rated_at, 'YYYYMMDD')::int                             as date_id,
    du.user_key,
    db.book_key,
    r.rating,
    r.rated_at
from {{ ref('stg_ratings') }} r
join {{ ref('dim_books') }} db on db.isbn = r.isbn
join {{ ref('dim_users') }} du
  on du.user_id = r.user_id
 and r.rated_at >= du.valid_from
 and r.rated_at <  du.valid_to
