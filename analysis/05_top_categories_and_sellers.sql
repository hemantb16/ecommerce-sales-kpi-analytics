-- Business question: Which 10 product categories and which 10 sellers bring in the most revenue?
-- Use only the marts: fact_orders, fact_order_items, dim_customer, dim_product, dim_seller, dim_date.
-- Reference them as {{ ref('fact_orders') }} etc.; dbt compile puts runnable SQL in target/compiled/.

