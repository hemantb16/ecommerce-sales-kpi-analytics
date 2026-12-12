-- One row per calendar day, with no gaps, from the first to the last date that appears in
-- any order (purchase, delivery or estimated delivery). Power BI needs a gap-free date table
-- for time intelligence such as year-over-year growth.

with bounds as (
    select
        min(order_date) as first_date,
        max(greatest(order_date, coalesce(delivered_date, order_date), estimated_delivery_date)) as last_date
    from {{ ref('stg_orders') }}
),

days as (
    select cast(day as date) as date_day
    from bounds, range(first_date, last_date + interval 1 day, interval 1 day) as t(day)
)

select
    date_day,
    year(date_day) as year,
    quarter(date_day) as quarter,
    month(date_day) as month,
    monthname(date_day) as month_name,
    strftime(date_day, '%Y-%m') as year_month,
    cast(date_trunc('month', date_day) as date) as month_start,
    isodow(date_day) as day_of_week,
    dayname(date_day) as day_name,
    isodow(date_day) in (6, 7) as is_weekend
from days
