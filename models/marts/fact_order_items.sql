-- Grain: one row per order line (one product in one order).
-- Order date, customer and status are copied from the order so item revenue can be sliced by
-- month, customer state, product category and seller without going through fact_orders.
-- item_revenue = price + freight: what the customer was charged for this line.

with items as (
    select * from {{ ref('stg_order_items') }}
),

orders as (
    select * from {{ ref('stg_orders') }}
)

select
    items.order_id || '-' || items.order_item_number as order_item_id,
    items.order_id,
    items.order_item_number,
    orders.order_date,
    orders.order_status,
    orders.customer_id,
    items.product_id,
    items.seller_id,
    items.price,
    items.freight,
    items.price + items.freight as item_revenue
from items
inner join orders on items.order_id = orders.order_id
