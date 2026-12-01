-- Dimenzia používateľov – SCD typ 2 (vek, povolanie, vzdelanie z snapshotu),
-- meno a pohlavie SCD typ 1 (vždy aktuálna hodnota). Povolanie a vzdelanie
-- sú denormalizované priamo do dimenzie (STAR schéma).
with versions as (
    select
        s.*,
        row_number() over (partition by s.user_id order by s.dbt_valid_from) as version_no
    from {{ ref('snp_users') }} s
)
select
    row_number() over (order by v.user_id, v.dbt_valid_from)::int  as user_key,
    v.user_id,
    u.f_name,
    u.l_name,
    u.gender,
    v.age,
    case
        when v.age < 25 then '18-24'
        when v.age < 35 then '25-34'
        when v.age < 45 then '35-44'
        when v.age < 55 then '45-54'
        when v.age < 65 then '55-64'
        else '65+'
    end                                                     as age_group,
    o.occupation_name,
    e.education_name,
    -- prvá verzia platí "odjakživa", aby sa na ňu napojili aj staršie hodnotenia
    case when v.version_no = 1 then timestamp '1900-01-01'
         else v.dbt_valid_from end                          as valid_from,
    coalesce(v.dbt_valid_to, timestamp '9999-12-31')        as valid_to,
    (v.dbt_valid_to is null)                                as is_current
from versions v
join {{ ref('stg_users') }}             u on u.user_id      = v.user_id
left join {{ ref('stg_occupations') }}  o on o.occupation_id = v.occupation_id
left join {{ ref('stg_education_levels') }} e on e.education_id = v.education_id
