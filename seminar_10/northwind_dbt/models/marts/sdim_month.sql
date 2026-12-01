select
    m                                              as month_id,
    lpad(m::text, 2, '0')                          as month,
    trim(to_char(make_date(2000, m, 1), 'Month'))  as month_name
from generate_series(1, 12) as g(m)
