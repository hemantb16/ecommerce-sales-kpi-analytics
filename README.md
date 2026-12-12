# E-commerce Sales KPI Analytics

Sales and delivery KPIs for about 100,000 orders of a Brazilian marketplace (2016 to 2018),
built with DuckDB, dbt, Power BI and Excel. Everything runs locally with free tools.

## Goal

Turn the raw order data of an online marketplace into a tested star schema and answer five
business questions:

1. How does revenue develop month over month?
2. How does the average order value change over time?
3. Which customer states get their orders on time least often?
4. Do late deliveries get worse review scores?
5. Which product categories and sellers bring in the most revenue?

The answers are delivered as SQL analyses, a 3-page Power BI report and an Excel KPI pack.

## Architecture

```mermaid
flowchart LR
    csv["9 Olist CSVs<br/>data/raw/"] -->|scripts/load_raw.py<br/>row count check| raw[("DuckDB<br/>raw schema")]
    raw --> stg["dbt staging<br/>7 views<br/>dataset-specific"]
    stg --> marts["dbt marts<br/>star schema<br/>6 tables"]
    marts --> tests{{"dbt tests<br/>38 tests"}}
    marts --> analysis["analysis/<br/>5 SQL questions"]
    marts -->|scripts/export_marts.py| export["data/export/<br/>Parquet + CSV"]
    export --> pbi["Power BI report"]
    export --> xl["Excel KPI pack"]
```

### Star schema

| Table | Grain |
|---|---|
| `fact_orders` | one row per order |
| `fact_order_items` | one row per order line (one product in one order) |
| `dim_customer` | one row per customer (a real person) |
| `dim_product` | one row per product |
| `dim_seller` | one row per seller |
| `dim_date` | one row per calendar day, no gaps |

### Reusing it with another dataset

`models/staging/` is the only layer that knows about Olist. It renames the source columns to
standard names (`order_id`, `order_date`, `customer_id`, `product_id`, `seller_id`, `price`,
`freight`, `payment_value`, `review_score`, `delivered_date`, `estimated_delivery_date`, ...),
fixes types and removes duplicates. Everything after it uses only those names.

To use another sales dataset:

1. Load its files into the `raw` schema (adjust `FILES` in `scripts/load_raw.py`).
2. Point `models/staging/_sources.yml` at the new tables.
3. Rewrite the seven `stg_*.sql` models so they output the same columns.

The marts, tests, analysis queries, export and reports stay unchanged.

## Data

The data is the [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce),
published by Olist on Kaggle under the
[CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/) licence.
Credit: Olist. The data is not included in this repository.

To get it: sign in to Kaggle, download the dataset from the page above, and unzip the 9 CSV
files directly into `data/raw/`.

## How to run

Requires Python 3.11 to 3.13 (dbt does not support 3.14 yet). Run everything from the repo
root: dbt reads `profiles.yml` from there.

```powershell
py -3.13 -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install -r requirements.txt
```

```powershell
python scripts/load_raw.py      # CSVs -> DuckDB raw tables, fails if row counts differ
dbt build                       # builds staging and marts, runs all tests
python -m pytest                # tests for the loader
python scripts/export_marts.py  # marts -> data/export/*.parquet and *.csv
```

Run the five business questions:

```powershell
dbt compile --select analysis
python scripts/run_analysis.py       # all, or e.g. `python scripts/run_analysis.py 03`
```

Power BI: open [powerbi/OlistKPI.pbip](powerbi/OlistKPI.pbip) in Power BI Desktop and click
Refresh (details in [docs/powerbi_guide.md](docs/powerbi_guide.md)). Excel: follow
[docs/excel_guide.md](docs/excel_guide.md).

## Test results

Full run from an empty database with `dbt build`:

```
Done. PASS=50 WARN=1 ERROR=0 SKIP=0 NO-OP=0 REUSED=0 TOTAL=51
```

13 models and 38 tests: `unique` and `not_null` on every key, `relationships` from both facts
to all dimensions, accepted values for order status, review score and delivery group, a `non_negative` test on
prices, freight, revenue and payments, and a reconciliation of item revenue with payments.

The one warning is intended. 98,362 orders reconcile to the cent and 1,024 differences have a
known cause (paid orders that were never shipped, card instalment interest). The remaining
55 orders are unexplained by the source data and are reported on every run instead of being
hidden. Details in [docs/data_quality.md](docs/data_quality.md).

The loader has a pytest check for review comments with line breaks inside quotes (`1 passed`).

## Screenshots

Power BI report ([powerbi/OlistKPI.pbip](powerbi/OlistKPI.pbip)):

**Revenue and orders**
![Revenue and orders](docs/screenshots/01_revenue.png)

**Delivery performance**
![Delivery performance](docs/screenshots/02_delivery.png)

**Categories and sellers**
![Categories and sellers](docs/screenshots/03_categories.png)

## Findings

From the queries in `analysis/` (revenue = item price + freight, canceled and unavailable
orders excluded; monthly figures use January 2017 to August 2018, the months with complete data).

1. **Growth came from more orders, not bigger baskets.** Revenue from January to August 2018
   was BRL 8.59M against BRL 3.57M in the same months of 2017 (+140.4 %). Orders grew almost as
   fast, from 22,562 to 53,531 (+137.3 %), while the average order value barely moved
   (BRL 158.45 to 160.53). The strongest month was November 2017 with BRL 1.17M
   (+53.3 % on October).

2. **Late deliveries cost reviews, and quickly.** Orders delivered on or before the estimated
   date average 4.29 stars, and 9.3 % of them get 1 or 2 stars. Being 1 to 3 days late drops the
   average to 3.29 with 32.1 % low scores; more than 7 days late gives 1.70 stars and 79.3 % low
   scores (95,830 reviewed, delivered orders).

3. **Delivery reliability depends on the region.** 93.2 % of delivered orders arrive on time
   overall, but only 78.6 % in Alagoas (AL, 397 orders, 24.5 days on average) and 82.6 % in
   Maranhão (MA). São Paulo (SP), with 40,495 orders, reaches 95.5 % in 8.7 days. Rio de Janeiro
   stands out as a large market below average: 12,353 orders at 87.9 % on time.

## Project structure

```
scripts/            load_raw.py, export_marts.py, test_load_raw.py
models/staging/     one model per source, the only Olist-specific code
models/marts/       star schema and its tests (_marts.yml)
tests/              reconciliation test and the non_negative generic test
analysis/           the five business questions
powerbi/            Power BI Project: semantic model (TMDL, with all DAX measures) and report
docs/               Power BI guide, Excel guide, data quality notes, backlog
```

## Tools and licences

| Tool | Licence |
|------|---------|
| Python | PSF License |
| DuckDB | MIT |
| dbt-core | Apache 2.0 |
| dbt-duckdb | Apache 2.0 |
| pandas | BSD 3-Clause |
| pytest | MIT |
| Power BI Desktop | Free Microsoft desktop app (proprietary) |
| Excel | Microsoft 365, via university licence |
