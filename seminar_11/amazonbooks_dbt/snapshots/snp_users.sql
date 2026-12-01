-- SCD typ 2 pre používateľov: sleduje zmeny veku, povolania a vzdelania.
-- Pri každom "dbt snapshot" sa pri zmene uzavrie stará verzia (dbt_valid_to)
-- a vloží sa nová. Meno a pohlavie sa nesledujú (SCD typ 1 v dim_users).
{% snapshot snp_users %}
{{
    config(
        target_schema = 'snapshots',
        unique_key    = 'user_id',
        strategy      = 'check',
        check_cols    = ['age', 'occupation_id', 'education_id']
    )
}}
select user_id, age, occupation_id, education_id
from {{ ref('stg_users') }}
{% endsnapshot %}
