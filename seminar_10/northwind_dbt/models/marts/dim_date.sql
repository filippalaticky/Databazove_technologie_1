select
    date_id,
    week,
    year,
    day_id     as day,
    month_id   as month,
    quarter_id as quarter
from {{ ref('stg_order_dates') }}
