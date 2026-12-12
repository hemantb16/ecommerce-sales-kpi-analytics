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
    marts --> tests{{"dbt tests<br/>36 tests"}}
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

Then follow [docs/powerbi_guide.md](docs/powerbi_guide.md) and
[docs/excel_guide.md](docs/excel_guide.md).

## Test results

Full run from an empty database with `dbt build`:

```
Done. PASS=48 WARN=1 ERROR=0 SKIP=0 NO-OP=0 REUSED=0 TOTAL=49
```

13 models and 36 tests: `unique` and `not_null` on every key, `relationships` from both facts
to all dimensions, accepted values for order status and review score, a `non_negative` test on
prices, freight, revenue and payments, and a reconciliation of item revenue with payments.

The one warning is intended. 98,362 orders reconcile to the cent and 1,024 differences have a
known cause (paid orders that were never shipped, card instalment interest). The remaining
55 orders are unexplained by the source data and are reported on every run instead of being
hidden. Details in [docs/data_quality.md](docs/data_quality.md).

The loader has a pytest check for review comments with line breaks inside quotes (`1 passed`).

## Screenshots

Report screenshots go in [docs/screenshots/](docs/screenshots/).

## Findings

To be written from the analysis results.

## Project structure

```
scripts/            load_raw.py, export_marts.py, test_load_raw.py
models/staging/     one model per source, the only Olist-specific code
models/marts/       star schema and its tests (_marts.yml)
tests/              reconciliation test and the non_negative generic test
analysis/           the five business questions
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
