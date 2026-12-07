select
    purchase_id,
    md5(cast(user_id as varchar))    as user_key,
    md5(cast(product_id as varchar)) as product_key,
    date_key,
    added_to_cart_at,
    purchased_at,
    returned_at,
    price,
    is_returned,
    hours_to_purchase
from {{ ref('int_purchases_enriched') }}