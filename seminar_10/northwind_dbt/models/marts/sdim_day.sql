select
    extract(isodow from d)::int   as day_id,
    trim(to_char(d, 'Day'))       as day,
    to_char(d, 'Dy')              as day_of_week
from generate_series(date '2024-01-01', date '2024-01-07', interval '1 day') as g(d)  -- 1.1.2024 = pondelok
