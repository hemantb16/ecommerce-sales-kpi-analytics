# E-commerce Sales KPI Analytics

Sales and delivery KPIs for about 100,000 orders of a Brazilian marketplace (2016 to 2018),
built with DuckDB, dbt, Power BI and Excel.

> Work in progress. Sections marked TODO are filled in as the project is built.

## Goal

TODO

## Architecture

TODO: Mermaid diagram.

The dbt models are layered so the project is reusable:

- `models/staging/` is the only dataset-specific layer. It renames the source columns to
  standard names (order_id, order_date, customer_id, price, freight, ...), fixes types and
  removes duplicates.
- `models/marts/` builds the star schema using only those standard names.

To use another sales dataset, rewrite the staging models; the marts, tests, analysis queries
and reports stay the same.

## Data

The data is the [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce),
published by Olist on Kaggle under the
[CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/) licence.
It is not included in this repository.

To get it: sign in to Kaggle, download the dataset from the page above, and unzip the 9 CSV
files into `data/raw/`.

## How to run

Requires Python 3.11 to 3.13 (dbt does not support 3.14 yet).

```powershell
py -3.13 -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install -r requirements.txt
dbt debug
```

Load the CSVs into DuckDB (tables in the `raw` schema of `data/olist.duckdb`). The script
stops with an error if a file is missing or a table's row count differs from its CSV:

```powershell
python scripts/load_raw.py
python -m pytest
```

Build the dbt models (run from the repo root, where `profiles.yml` is):

```powershell
dbt run
```

## Test results

TODO

## Screenshots

TODO: `docs/screenshots/`

## Findings

TODO: three findings with numbers from the analysis.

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
