with purchases as (
    select * from {{ ref('stg_purchases') }}
),

products as (
    select product_id, list_price from {{ ref('stg_products') }}
)

select
    p.purchase_id,
    p.user_id,
    p.product_id,
    p.added_to_cart_at,
    p.purchased_at,
    p.returned_at,
    cast(p.purchased_at as date)                              as purchase_date,
    cast(strftime(p.purchased_at, '%Y%m%d') as integer)       as date_key,
    pr.list_price                                             as price,
    p.returned_at is not null                                 as is_returned,
    date_diff('hour', p.added_to_cart_at, p.purchased_at)     as hours_to_purchase
from purchases p
left join products pr
    on p.product_id = pr.product_id
where p.purchased_at is not null