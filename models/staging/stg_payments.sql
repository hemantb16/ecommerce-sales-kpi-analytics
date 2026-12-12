-- One row per payment.
-- An order can be paid in several parts (e.g. credit card plus voucher), numbered by
-- payment_sequential; sum payment_value per order to get what the customer paid.
-- Kept as they are: 3 'not_defined' payments of 0.00 and 2 card payments with 0 installments,
-- so the reconciliation test can show them instead of them disappearing here.

select
    order_id,
    cast(payment_sequential as integer) as payment_sequence,
    payment_type,
    cast(payment_installments as integer) as installments,
    cast(payment_value as decimal(12, 2)) as payment_value
from {{ source('olist', 'order_payments') }}
