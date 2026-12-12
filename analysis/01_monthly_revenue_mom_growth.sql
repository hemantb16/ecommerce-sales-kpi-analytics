-- Business question: How much revenue do we make each month, and how much does it grow or shrink month over month?
-- Use only the marts: fact_orders, fact_order_items, dim_customer, dim_product, dim_seller, dim_date.
-- Reference them as {{ ref('fact_orders') }} etc.; dbt compile puts runnable SQL in target/compiled/.

