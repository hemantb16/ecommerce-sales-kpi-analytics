-- One row per order.
-- Olist creates a new customer_id for every order; the real person is customer_unique_id,
-- so customer_id here is that person. The delivery address stays on the order, because one
-- person can order to different addresses.
-- Timestamps become dates: the KPIs are daily, and "on time" means delivered on or before
-- the estimated delivery date (which Olist stores without a time).
-- No deduplication needed: order_id is unique in the source.

with orders as (
    select * from {{ source('olist', 'orders') }}
),

customers as (
    select * from {{ source('olist', 'customers') }}
)

select
    orders.order_id,
    customers.customer_unique_id as customer_id,
    orders.order_status,
    cast(cast(orders.order_purchase_timestamp as timestamp) as date) as order_date,
    cast(cast(orders.order_approved_at as timestamp) as date) as approved_date,
    cast(cast(orders.order_delivered_carrier_date as timestamp) as date) as shipped_date,
    cast(cast(orders.order_delivered_customer_date as timestamp) as date) as delivered_date,
    cast(cast(orders.order_estimated_delivery_date as timestamp) as date) as estimated_delivery_date,
    customers.customer_zip_code_prefix as delivery_zip_code_prefix,
    customers.customer_city as delivery_city,
    customers.customer_state as delivery_state
from orders
inner join customers on orders.customer_id = customers.customer_id
