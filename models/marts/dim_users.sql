select
    md5(cast(user_id as varchar)) as user_key,
    user_id,
    user_name,
    email,
    gender,
    age,
    age_group,
    nationality,
    language,
    occupation,
    academic_degree,
    blood_type,
    city,
    state,
    country,
    created_at
from {{ ref('int_users_enriched') }}