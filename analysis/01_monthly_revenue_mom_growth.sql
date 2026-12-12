-- Business question: How much revenue do we make each month, and how much does it grow or shrink month over month?
-- Revenue = item price + freight, excluding canceled and unavailable orders (same rule as the reports).
-- Months come from dim_date so a month without orders shows as 0 instead of being skipped;
-- otherwise lag() would compare with a month that is not the previous one.
-- Window: 2017-01 to 2018-08. Before and after, the data is incomplete (0 to 293 orders a
-- month), which produces meaningless growth rates such as +697,879 %.

with months as (
    select distinct month_start
    from {{ ref('dim_date') }}
    where month_start between date '2017-01-01' and date '2018-08-01'
),

monthly as (
    select
        date_trunc('month', order_date) as month_start,
        sum(order_revenue) as revenue,
        count(*) as orders
    from {{ ref('fact_orders') }}
    where order_status not in ('canceled', 'unavailable')
    group by 1
)

select
    months.month_start,
    coalesce(monthly.revenue, 0) as revenue,
    coalesce(monthly.orders, 0) as orders,
    round(
        100.0 * (coalesce(monthly.revenue, 0) / nullif(lag(coalesce(monthly.revenue, 0)) over (order by months.month_start), 0) - 1),
        1
    ) as mom_growth_pct
from months
left join monthly on months.month_start = cast(monthly.month_start as date)
order by months.month_start
