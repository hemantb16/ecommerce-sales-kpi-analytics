"""Export the mart tables from DuckDB to data/export/ for Power BI and Excel.

Parquet keeps column types (dates stay dates, decimals stay decimals) and is what Power BI
should import. CSV is written as well because every Excel version can open it.
Run `dbt build` first so the marts are up to date.
"""

import sys
from pathlib import Path

import duckdb

ROOT = Path(__file__).resolve().parent.parent
DB_PATH = ROOT / "data" / "olist.duckdb"
EXPORT_DIR = ROOT / "data" / "export"

TABLES = ["fact_orders", "fact_order_items", "dim_customer", "dim_product", "dim_seller", "dim_date"]


def main() -> int:
    EXPORT_DIR.mkdir(parents=True, exist_ok=True)
    with duckdb.connect(str(DB_PATH), read_only=True) as con:
        for table in TABLES:
            rows = con.execute(f"select count(*) from main.{table}").fetchone()[0]
            for fmt, options in [("parquet", "(format parquet)"), ("csv", "(format csv, header true)")]:
                target = EXPORT_DIR / f"{table}.{fmt}"
                con.execute(f"copy main.{table} to '{target.as_posix()}' {options}")
            print(f"{table:18} {rows:>9,} rows -> {table}.parquet, {table}.csv")
    print(f"Written to {EXPORT_DIR.relative_to(ROOT)}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
