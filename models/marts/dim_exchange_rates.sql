with dates as (
    select date_key, full_date from {{ ref('dim_date') }}
),

rates as (
    select * from {{ ref('stg_bundesbank_exchange_rates') }}
)

select
    d.date_key,
    r.base_currency,
    r.quote_currency,
    r.rate                       as rate_pyg_per_usd,
    r.rate_date                  as source_rate_date,
    r.rate_date <> d.full_date   as is_carried_forward
from dates d
asof left join rates r
    on d.full_date >= r.rate_date