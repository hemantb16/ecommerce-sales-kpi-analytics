-- One row per reviewed order.
-- 551 orders have more than one review; the most recent one is kept as the customer's final
-- verdict, so averages are not weighted towards orders that were reviewed twice.
-- review_id is not unique in the source (one review can cover several orders), so it is
-- kept as an attribute but not used as a key.

select
    order_id,
    review_id,
    cast(review_score as integer) as review_score,
    cast(cast(review_creation_date as timestamp) as date) as review_date
from {{ source('olist', 'order_reviews') }}
qualify row_number() over (
    partition by order_id
    order by
        cast(review_creation_date as timestamp) desc,
        cast(review_answer_timestamp as timestamp) desc,
        review_id
) = 1
