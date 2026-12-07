with bounds as (
    select
        min(purchase_date) as min_date,
        max(purchase_date) as max_date
    from {{ ref('int_purchases_enriched') }}
),

spine as (
    select cast(
        unnest(generate_series(
            cast(min_date as timestamp),
            cast(max_date as timestamp),
            interval 1 day
        )) as date
    ) as date_day
    from bounds
)

select
    cast(strftime(date_day, '%Y%m%d') as integer) as date_key,
    date_day                                      as full_date,
    year(date_day)                                as year,
    quarter(date_day)                             as quarter,
    month(date_day)                               as month,
    monthname(date_day)                           as month_name,
    weekofyear(date_day)                          as week,
    dayname(date_day)                             as day_name,
    dayofweek(date_day) in (0, 6)                 as is_weekend
from spine