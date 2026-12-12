-- Grain: one row per order.
-- Items and payments are summed to the order first, then joined, so an order with
-- 3 items and 2 payments is not multiplied into 6 rows (join fan-out).
-- Orders without items (mostly unavailable or canceled) get 0 revenue, not null.
-- is_on_time is null for orders that were never delivered: they are neither on time nor late.

with orders as (
    select * from {{ ref('stg_orders') }}
),

items as (
    select
        order_id,
        count(*) as item_count,
        sum(price) as items_price,
        sum(freight) as items_freight,
        sum(price + freight) as order_revenue
    from {{ ref('stg_order_items') }}
    group by order_id
),

payments as (
    select
        order_id,
        sum(payment_value) as payment_value
    from {{ ref('stg_payments') }}
    group by order_id
),

reviews as (
    select * from {{ ref('stg_reviews') }}
)

select
    orders.order_id,
    orders.customer_id,
    orders.order_date,
    orders.order_status,
    orders.delivered_date,
    orders.estimated_delivery_date,
    orders.delivery_city,
    orders.delivery_state,
    coalesce(items.item_count, 0) as item_count,
    coalesce(items.items_price, 0) as items_price,
    coalesce(items.items_freight, 0) as items_freight,
    coalesce(items.order_revenue, 0) as order_revenue,
    coalesce(payments.payment_value, 0) as payment_value,
    reviews.review_score,
    orders.delivered_date is not null as is_delivered,
    orders.delivered_date - orders.order_date as delivery_days,
    case
        when orders.delivered_date is null then null
        else orders.delivered_date <= orders.estimated_delivery_date
    end as is_on_time,
    -- numbered so the groups sort in a sensible order in reports
    case
        when orders.delivered_date is null then '5. not delivered'
        when orders.delivered_date <= orders.estimated_delivery_date then '1. on time'
        when orders.delivered_date - orders.estimated_delivery_date <= 3 then '2. 1-3 days late'
        when orders.delivered_date - orders.estimated_delivery_date <= 7 then '3. 4-7 days late'
        else '4. more than 7 days late'
    end as delivery_group
from orders
left join items on orders.order_id = items.order_id
left join payments on orders.order_id = payments.order_id
left join reviews on orders.order_id = reviews.order_id
