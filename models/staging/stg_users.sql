with source as (
    select * from {{ source('raw', 'users') }}
),

renamed as (
    select
        id                          as user_id,
        name                        as user_name,
        email,
        gender,
        age,
        nationality,
        language,
        occupation,
        academic_degree,
        blood_type,
        address,
        cast(created_at as timestamp) as created_at,
        cast(updated_at as timestamp) as updated_at,
        _airbyte_extracted_at         as loaded_at
    from source
)

select * from renamed