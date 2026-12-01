select
    q          as quarter_id,
    'Q' || q   as quarter,
    'Q' || q || ' (' || to_char(make_date(2000, q*3-2, 1), 'Mon')
             || '-' || to_char(make_date(2000, q*3, 1), 'Mon') || ')' as quarter_label
from generate_series(1, 4) as g(q)
