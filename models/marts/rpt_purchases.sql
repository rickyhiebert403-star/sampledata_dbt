select
    f.purchase_id,
    f.purchased_at,
    d.full_date                          as purchase_date,
    date_trunc('month', d.full_date)     as purchase_month,
    u.country,
    u.age_group,
    p.make,
    p.model,
    p.price_tier,
    f.price                              as price_usd,
    e.rate_pyg_per_usd,
    round(f.price * e.rate_pyg_per_usd, 0) as price_pyg,
    f.is_returned,
    f.hours_to_purchase
from {{ ref('fct_purchases') }} f
left join {{ ref('dim_users') }}    u on f.user_key = u.user_key
left join {{ ref('dim_products') }} p on f.product_key = p.product_key
left join {{ ref('dim_date') }}     d on f.date_key = d.date_key
left join {{ ref('dim_exchange_rates') }} e on f.date_key = e.date_key