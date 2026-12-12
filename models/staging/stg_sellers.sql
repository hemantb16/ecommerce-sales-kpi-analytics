-- One row per seller. Only renames: seller_id is unique and all fields are clean text.

select
    seller_id,
    seller_zip_code_prefix as zip_code_prefix,
    seller_city as city,
    seller_state as state
from {{ source('olist', 'sellers') }}
