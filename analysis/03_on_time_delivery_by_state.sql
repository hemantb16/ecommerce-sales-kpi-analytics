-- Business question: Which customer states get their orders on time least often?
-- Only delivered orders count: an undelivered order is neither on time nor late.
-- delivery_state is the state the order was shipped to. The order count is shown so that
-- states with few orders are not over-interpreted.

select
    delivery_state,
    count(*) as delivered_orders,
    round(100.0 * avg(case when is_on_time then 1 else 0 end), 1) as on_time_rate_pct,
    round(avg(delivery_days), 1) as avg_delivery_days
from {{ ref('fact_orders') }}
where is_delivered
group by delivery_state
order by on_time_rate_pct, delivered_orders desc
