-- čas dňa s presnosťou na minútu (1440 riadkov), time_id = HHMM
select
    (h * 100 + m)                         as time_id,
    make_time(h, m, 0)                    as full_time,
    h                                     as hour,
    m                                     as minute,
    case
        when h < 6  then 'Night'
        when h < 12 then 'Morning'
        when h < 18 then 'Afternoon'
        else 'Evening'
    end                                   as part_of_day
from generate_series(0, 23) as hh(h)
cross join generate_series(0, 59) as mm(m)
