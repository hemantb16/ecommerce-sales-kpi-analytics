-- One row per customer (a real person), with their latest known address.

select
    customer_id,
    zip_code_prefix,
    city,
    state
from {{ ref('stg_customers') }}
