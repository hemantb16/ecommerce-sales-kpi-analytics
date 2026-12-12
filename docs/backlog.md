# Backlog

Three one-week sprints. Each story is one GitHub Projects item: paste the title as the item
title and the rest as its body. Labels are suggestions.

## Sprint 1: Foundation and data model

### US-01 Repository setup
`label: setup`
As a developer, I want a reproducible repository with pinned dependencies and a dbt project
connected to a local DuckDB file, so that anyone can clone and run the project for free.

Acceptance criteria
- Folder structure, `.gitignore` (ignores `data/` and `*.duckdb`), `requirements.txt` with pinned versions
- README skeleton with the Olist licence credit
- `dbt debug` passes against the local DuckDB file

### US-02 Load raw CSVs into DuckDB
`label: ingestion`
As an analyst, I want the 9 Olist CSVs loaded into DuckDB raw tables, so that I can model them with SQL.

Acceptance criteria
- Script checks that all 9 files exist and prints row counts and columns
- One raw table per CSV
- Script fails loudly if a table's row count differs from its CSV

### US-03 Staging models
`label: dbt`
As an analytics engineer, I want one staging model per source with standard column names, correct
types and no duplicates, so that everything downstream is dataset-independent.

Acceptance criteria
- Standard names (order_id, order_date, customer_id, price, freight, ...) used throughout
- Each model starts with a short comment explaining its cleaning
- Staging is the only folder that mentions Olist column names

### US-04 Star schema
`label: dbt`
As a BI developer, I want fact and dimension tables, so that Power BI and Excel get a simple model.

Acceptance criteria
- fact_orders, fact_order_items, dim_customer, dim_product, dim_seller, dim_date
- Grain of each fact table documented in its model YAML
- Marts reference only staging models

## Sprint 2: Quality, analysis and export

### US-05 Data quality tests
`label: data-quality`
As a data consumer, I want automated tests on the model, so that I can trust the numbers.

Acceptance criteria
- unique and not_null on keys; relationships from facts to dimensions
- accepted values on order status; no negative prices
- Custom test: item revenue reconciles with payments, with differences explained, not hidden
- `dbt build` passes; test results recorded for the README

### US-06 Business analysis SQL
`label: analysis`
As a business stakeholder, I want answers to five KPI questions, so that I can understand sales and delivery.

Acceptance criteria
- `analysis/` holds 5 files: monthly revenue and MoM growth, AOV by month, on-time rate by state,
  late delivery vs review score, top 10 categories and sellers
- Queries written by me, then reviewed for correctness and performance

### US-07 Export marts for BI tools
`label: export`
As a BI developer, I want the mart tables exported to files, so that Power BI Desktop and Excel can import them.

Acceptance criteria
- One file per mart table in `data/export/`
- Export is a single repeatable command; files are not committed

## Sprint 3: Reporting and documentation

### US-08 Power BI report guide
`label: bi`
As a report builder, I want step-by-step instructions for a 3-page report, so that I can build it in Power BI Desktop.

Acceptance criteria
- `docs/powerbi_guide.md`: pages for revenue/orders KPIs, delivery performance, categories/sellers
- Relationships to set and business definitions of the DAX measures (total revenue, AOV, YoY growth,
  on-time rate, average review score)
- DAX written by me and reviewed

### US-09 Excel KPI pack guide
`label: bi`
As a finance user, I want a monthly KPI sheet in Excel, so that I can work with the numbers without Power BI.

Acceptance criteria
- `docs/excel_guide.md`: Power Query import from the export files and a monthly pivot table

### US-10 Final README
`label: docs`
As a recruiter or reviewer, I want a clear README, so that I can understand and run the project in minutes.

Acceptance criteria
- Goal, Mermaid architecture diagram, how to get the data (Kaggle link, licence), how to run
- Test results, screenshots folder, and a Findings section with 3 findings and real numbers from my analysis
