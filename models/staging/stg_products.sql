-- One row per product.
-- Category names are translated to English. Two categories are missing from Olist's
-- translation table and keep their Portuguese name; 610 products have no category and
-- get 'unknown', so they still show up in category totals.
-- Olist's misspelt description columns (product_name_lenght, ...) are not needed and dropped.

with products as (
    select * from {{ source('olist', 'products') }}
),

translation as (
    select * from {{ source('olist', 'product_category_name_translation') }}
)

select
    products.product_id,
    coalesce(
        translation.product_category_name_english,
        products.product_category_name,
        'unknown'
    ) as category,
    cast(products.product_weight_g as integer) as weight_g
from products
left join translation on products.product_category_name = translation.product_category_name
