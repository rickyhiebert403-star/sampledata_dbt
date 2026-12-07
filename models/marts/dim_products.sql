with products as (
    select * from {{ ref('stg_products') }}
)

select
    md5(cast(product_id as varchar)) as product_key,
    product_id,
    make,
    model,
    model_year,
    list_price,
    case ntile(3) over (order by list_price)
        when 1 then 'Bajo'
        when 2 then 'Medio'
        else 'Alto'
    end                              as price_tier,
    created_at
from products