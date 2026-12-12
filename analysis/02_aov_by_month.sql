-- Business question: What is the average order value (revenue per order) in each month?
-- AOV = total revenue / number of orders, computed from the monthly totals. Averaging the
-- order_revenue column would give the same number here, but dividing totals is the definition
-- that also works when you combine months (an average of monthly averages would be wrong).
-- Window: 2017-01 to 2018-08, the months with complete data (see query 01).

select
    cast(date_trunc('month', order_date) as date) as month_start,
    count(*) as orders,
    sum(order_revenue) as revenue,
    round(sum(order_revenue) / count(*), 2) as aov
from {{ ref('fact_orders') }}
where order_status not in ('canceled', 'unavailable')
    and order_date between date '2017-01-01' and date '2018-08-31'
group by 1
order by 1
