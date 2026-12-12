-- One row per real customer.
-- Olist has one row per order (customer_id); customer_unique_id is the person. This collapses
-- 99,441 rows into 96,096 customers. Where a person used several addresses (39 people ordered
-- to more than one state), the address of their latest order is kept.

with customers as (
    select * from {{ source('olist', 'customers') }}
),

orders as (
    select * from {{ source('olist', 'orders') }}
)

select
    customers.customer_unique_id as customer_id,
    customers.customer_zip_code_prefix as zip_code_prefix,
    customers.customer_city as city,
    customers.customer_state as state
from customers
inner join orders on customers.customer_id = orders.customer_id
qualify row_number() over (
    partition by customers.customer_unique_id
    order by cast(orders.order_purchase_timestamp as timestamp) desc, orders.order_id
) = 1
