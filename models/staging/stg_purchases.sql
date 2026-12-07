with source as (
    select * from {{ source('raw', 'purchases') }}
),

renamed as (
    select
        id                                  as purchase_id,
        user_id,
        product_id,
        cast(added_to_cart_at as timestamp) as added_to_cart_at,
        cast(purchased_at as timestamp)     as purchased_at,
        cast(returned_at as timestamp)      as returned_at,
        _airbyte_extracted_at               as loaded_at
    from source
)

select * from renamed