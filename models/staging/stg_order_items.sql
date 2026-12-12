-- One row per order line.
-- Olist's order_item_id is the line number inside an order (1, 2, 3 ...), not a unique id,
-- so it is renamed to order_item_number. Money is cast to decimal so sums are exact
-- (floating point would give rounding noise in revenue totals).
-- No deduplication needed: (order_id, order_item_number) is unique in the source.

select
    order_id,
    cast(order_item_id as integer) as order_item_number,
    product_id,
    seller_id,
    cast(price as decimal(12, 2)) as price,
    cast(freight_value as decimal(12, 2)) as freight
from {{ source('olist', 'order_items') }}
