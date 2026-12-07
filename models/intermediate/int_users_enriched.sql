with users as (
    select * from {{ ref('stg_users') }}
)

select
    user_id,
    user_name,
    email,
    gender,
    age,
    case
        when age < 18 then 'Menor de 18'
        when age < 30 then '18-29'
        when age < 45 then '30-44'
        when age < 60 then '45-59'
        else '60+'
    end                                         as age_group,
    nationality,
    language,
    occupation,
    academic_degree,
    blood_type,
    json_extract_string(address, '$.city')      as city,
    json_extract_string(address, '$.state')     as state,
    json_extract_string(address, '$.country')   as country,
    created_at
from users