# Power BI report guide

A 3-page report in Power BI Desktop on top of the exported star schema.

**Ready-made version:** [powerbi/OlistKPI.pbip](../powerbi/OlistKPI.pbip) is a Power BI
Project (text files, no data). Open it in Power BI Desktop and click **Home → Refresh**. If the
repo is not in `D:\Projects\ecommerce-sales-kpi-analytics`, change the `ExportFolder`
parameter first (Transform data → Manage parameters). The measures with their DAX are in
`powerbi/OlistKPI.SemanticModel/definition/tables/fact_orders.tmdl` and `fact_order_items.tmdl`.

The rest of this guide explains how the report is built, step by step.

Before you start, refresh the export:

```powershell
dbt build
python scripts/export_marts.py
```

## 1. Import the tables

1. Home → Get data → More… → search **Parquet** → Connect.
2. Paste the full path of one file, e.g.
   `D:\Projects\ecommerce-sales-kpi-analytics\data\export\fact_orders.parquet`, then **Load**.
3. Repeat for `fact_order_items`, `dim_customer`, `dim_product`, `dim_seller`, `dim_date`.

If the Parquet connector does not accept a local path in your version, use
Get data → Blank query → Advanced editor and enter
`Parquet.Document(File.Contents("D:\...\data\export\fact_orders.parquet"))`.

Parquet keeps the types from DuckDB, so dates arrive as dates and money as decimals.
Check in Table view that `order_date` is a Date and `order_revenue` a Decimal number.

## 2. Model

Open Model view. Delete any relationships Power BI created automatically, then create these.
All are many-to-one (`*` → `1`), single cross-filter direction, from the fact to the dimension.

| From (many) | To (one) | Active |
|---|---|---|
| fact_orders[customer_id] | dim_customer[customer_id] | yes |
| fact_orders[order_date] | dim_date[date_day] | yes |
| fact_order_items[customer_id] | dim_customer[customer_id] | yes |
| fact_order_items[order_date] | dim_date[date_day] | yes |
| fact_order_items[product_id] | dim_product[product_id] | yes |
| fact_order_items[seller_id] | dim_seller[seller_id] | yes |

Do **not** relate `fact_order_items` to `fact_orders`. Both facts reach `dim_date` and
`dim_customer` on their own; a fact-to-fact link would create two filter paths to the same
dimension, and Power BI would have to switch one off. Shared dimensions are how two facts are
combined in a star schema.

Then:

- Select `dim_date` → Table tools → **Mark as date table** → column `date_day`. Time
  intelligence functions (e.g. same period last year) need this.
- In `dim_date`, set `month_name` → Sort by column → `month`.
- Hide the key columns on the fact tables (`customer_id`, `product_id`, `seller_id`,
  `order_date`) so report builders use the dimension columns instead.

**Why a star schema:** each filter flows one way, from a small dimension to a large fact.
That keeps the filters easy to follow and the measures simple.

## 3. Measures

Create a table called `_Measures` (Enter data → empty table) to keep the measures in one
place. Format money as BRL with 2 decimals and rates as percentages.

**DAX context in one paragraph.** A measure is evaluated in a *filter context*: the filters
coming from the visual (the row's month, a slicer, a page filter). `SUM` simply adds up what
survives those filters. A calculated column is evaluated in *row context*, row by row, once at
refresh. Use measures for everything below; functions like `CALCULATE` change the filter
context (for example to remove the canceled orders, or to move to last year).

Status rule used by the revenue measures: **exclude orders with status `canceled` or
`unavailable`.** Those were not sold. All other statuses count (most are `delivered`).

| Measure | Table | Business definition |
|---|---|---|
| Total Revenue | fact_orders (`order_revenue`) | Sum of item price + freight over orders that are not canceled or unavailable. Payments are not used: they include card instalment interest (see `docs/data_quality.md`). |
| Item Revenue | fact_order_items (`item_revenue`) | Same definition at order-line level, for category and seller visuals. For the same filters it must equal Total Revenue; check this once with a card of each. |
| Orders | fact_orders | Number of distinct orders under the same status rule. |
| Average Order Value (AOV) | – | Total Revenue / Orders. |
| Revenue YoY Growth % | – | (Total Revenue − Total Revenue for the same period one year earlier) / Total Revenue one year earlier. Blank when there is no earlier year. |
| On-time Rate | fact_orders | Delivered orders with `is_on_time` = true / all delivered orders (orders where `is_on_time` is not blank). Undelivered orders are left out, not counted as late. |
| Average Review Score | fact_orders | Average of `review_score` over orders that have a review (1 to 5). |
| Average Delivery Days | fact_orders | Average of `delivery_days` (purchase date to delivery date) over delivered orders. Helper for page 2. |

Watch the edges of the time range: the first and last months contain far fewer orders than
the rest. Look at Orders by month before you read growth rates there, and say in the report
which months you compare.

## 4. Pages

Keep the look restrained: white background, one accent colour for the main series, grey
for everything else, no 3D or gradients, the same number formats everywhere. Use a short
title on each page that states what the page answers.

### Page 1 – Revenue and orders

- Cards: Total Revenue, Orders, AOV, Revenue YoY Growth %.
- Line chart: Total Revenue by `dim_date[month_start]` (axis type continuous).
- Column chart: Orders by `dim_date[month_start]`.
- Slicer: `dim_date[year]`.

### Page 2 – Delivery performance

- Cards: On-time Rate, Average Delivery Days, Average Review Score.
- Bar chart: On-time Rate by `fact_orders[delivery_state]`, sorted ascending so the worst
  states are on top. Use the delivery state on the order, not the customer's current state:
  it is where the parcel went.
- Clustered column: Average Review Score by `fact_orders[is_on_time]` (true / false).
- Line chart: On-time Rate by `dim_date[month_start]`.

### Page 3 – Categories and sellers

- Bar chart: Item Revenue by `dim_product[category]`, visual filter **Top N = 10** by Item Revenue.
- Table: `dim_seller[seller_id]`, `dim_seller[state]`, Item Revenue, with a Top N = 10 filter.
- Slicer: `dim_date[year]` (works on both visuals through `fact_order_items`).

## 5. Save, screenshots, Git

- Do not commit the `.pbix` file: it contains the imported data, and the data must not be
  on GitHub (licence and rule of this repo). `*.pbix` is in `.gitignore`.
- If your version offers **File → Save as → Power BI project (.pbip)**, that saves the model
  and your DAX as text files you can commit; its data cache (`.pbi/cache.abf`) is ignored.
- Export one PNG per page into `docs/screenshots/` (e.g. `01_revenue.png`) for the README.
