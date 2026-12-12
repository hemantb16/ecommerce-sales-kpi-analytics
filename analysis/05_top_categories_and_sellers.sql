-- Business question: Which 10 product categories and which 10 sellers bring in the most revenue?
-- Uses order lines (fact_order_items), because category and seller belong to a line, not to
-- an order: one order can contain products from several categories and sellers.
-- Same revenue rule as everywhere: price + freight, canceled and unavailable orders excluded.
-- Both rankings are returned in one result, told apart by the ranking column.

with lines as (
    select
        items.item_revenue,
        items.order_id,
        products.category,
        items.seller_id
    from {{ ref('fact_order_items') }} as items
    inner join {{ ref('dim_product') }} as products on items.product_id = products.product_id
    where items.order_status not in ('canceled', 'unavailable')
),

ranked as (
    select 'category' as ranking, category as name, sum(item_revenue) as revenue, count(distinct order_id) as orders
    from lines group by category
    union all
    select 'seller', seller_id, sum(item_revenue), count(distinct order_id)
    from lines group by seller_id
)

select
    ranking,
    rank() over (partition by ranking order by revenue desc) as rank,
    name,
    revenue,
    orders,
    round(100.0 * revenue / sum(revenue) over (partition by ranking), 1) as share_of_revenue_pct
from ranked
qualify rank <= 10
order by ranking, rank
