-- Item revenue (price + freight) per order should equal what the customer paid.
-- Differences that have a known cause are excluded; every other order is returned.
--   * Orders without items (canceled or unavailable): payment was taken, nothing shipped.
--   * Paid more with more than one instalment: card instalment interest is added to payments.
-- What remains is unexplained by the source data (paid less, small surpluses without
-- instalments, one order without payment). These rows are reported as a warning, not hidden;
-- the test fails only if they exceed 100 orders, which would mean a modelling error.
-- See docs/data_quality.md for the full breakdown.

{{ config(severity = 'error', warn_if = '>0', error_if = '>100') }}

with payments as (
    select order_id, max(installments) as max_installments
    from {{ ref('stg_payments') }}
    group by order_id
)

select
    orders.order_id,
    orders.order_status,
    orders.order_revenue,
    orders.payment_value,
    orders.payment_value - orders.order_revenue as difference
from {{ ref('fact_orders') }} as orders
left join payments on orders.order_id = payments.order_id
where abs(orders.payment_value - orders.order_revenue) > 0.01
    and orders.item_count > 0
    and not (orders.payment_value > orders.order_revenue and payments.max_installments > 1)
