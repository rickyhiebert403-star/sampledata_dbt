with source as (
    select * from {{ source('raw', 'products') }}
),

renamed as (
    select
        id                            as product_id,
        make,
        model,
        year                          as model_year,
        price                         as list_price,
        cast(created_at as timestamp) as created_at,
        _airbyte_extracted_at         as loaded_at
    from source
)

select * from renamed