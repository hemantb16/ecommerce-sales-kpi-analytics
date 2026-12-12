-- Business question: Do orders that arrive late get worse review scores than orders that arrive on time?
-- Use only the marts: fact_orders, fact_order_items, dim_customer, dim_product, dim_seller, dim_date.
-- Reference them as {{ ref('fact_orders') }} etc.; dbt compile puts runnable SQL in target/compiled/.

