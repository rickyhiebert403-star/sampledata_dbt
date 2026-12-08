select
    cast(rate_date as date)   as rate_date,
    upper(base_currency)      as base_currency,
    upper(quote_currency)     as quote_currency,
    cast(rate as double)      as rate,
    _airbyte_extracted_at     as loaded_at
from {{ source('raw', 'bundesbank_exchange_rates') }}
where rate is not null