-- Business question: Do orders that arrive late get worse review scores than orders that arrive on time?
-- Delivered orders with a review, grouped by how late they arrived compared with the
-- estimated delivery date. Besides the average score, the share of 1- and 2-star reviews
-- shows whether lateness produces clearly unhappy customers, not just slightly lower scores.

with reviewed as (
    select
        delivered_date - estimated_delivery_date as days_late,
        review_score
    from {{ ref('fact_orders') }}
    where is_delivered and review_score is not null
)

select
    case
        when days_late <= 0 then '1. on time'
        when days_late <= 3 then '2. 1-3 days late'
        when days_late <= 7 then '3. 4-7 days late'
        else '4. more than 7 days late'
    end as delivery_group,
    count(*) as reviewed_orders,
    round(avg(review_score), 2) as avg_review_score,
    round(100.0 * avg(case when review_score <= 2 then 1 else 0 end), 1) as low_score_pct
from reviewed
group by 1
order by 1
