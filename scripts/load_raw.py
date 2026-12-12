"""Load the 9 Olist CSVs from data/raw/ into DuckDB tables in the `raw` schema.

Every column is loaded as text (all_varchar): the raw layer is an exact copy of the files,
and type fixing happens in the dbt staging models, where it is visible and tested.
After each load the table's row count is compared with the CSV's record count.
"""

import csv
import sys
from pathlib import Path

import duckdb

ROOT = Path(__file__).resolve().parent.parent
RAW_DIR = ROOT / "data" / "raw"
DB_PATH = ROOT / "data" / "olist.duckdb"  # same file as in profiles.yml

# CSV file name -> raw table name
FILES = {
    "olist_customers_dataset.csv": "customers",
    "olist_geolocation_dataset.csv": "geolocation",
    "olist_orders_dataset.csv": "orders",
    "olist_order_items_dataset.csv": "order_items",
    "olist_order_payments_dataset.csv": "order_payments",
    "olist_order_reviews_dataset.csv": "order_reviews",
    "olist_products_dataset.csv": "products",
    "olist_sellers_dataset.csv": "sellers",
    "product_category_name_translation.csv": "product_category_name_translation",
}


def read_header_and_count(path: Path) -> tuple[list[str], int]:
    """Return the CSV header and its number of records.

    Uses a CSV parser, not a line count: review comments contain line breaks inside
    quotes, so one record can span several lines.
    """
    with open(path, newline="", encoding="utf-8-sig") as f:
        reader = csv.reader(f)
        header = next(reader)
        return header, sum(1 for _ in reader)


def load_table(con: duckdb.DuckDBPyConnection, path: Path, table: str) -> int:
    """(Re)create raw.<table> from the CSV and return its row count."""
    con.execute(
        f"create or replace table raw.{table} as "
        "select * from read_csv(?, header = true, all_varchar = true)",
        [str(path)],
    )
    return con.execute(f"select count(*) from raw.{table}").fetchone()[0]


def main() -> int:
    missing = [name for name in FILES if not (RAW_DIR / name).exists()]
    if missing:
        print(f"Missing in {RAW_DIR}: {', '.join(missing)}")
        return 1

    mismatches = []
    with duckdb.connect(str(DB_PATH)) as con:
        con.execute("create schema if not exists raw")
        for name, table in FILES.items():
            header, csv_rows = read_header_and_count(RAW_DIR / name)
            db_rows = load_table(con, RAW_DIR / name, table)
            status = "ok" if csv_rows == db_rows else "MISMATCH"
            print(f"raw.{table:36} csv={csv_rows:>9,} db={db_rows:>9,} {status}")
            print(f"    columns: {', '.join(header)}")
            if status != "ok":
                mismatches.append(table)

    if mismatches:
        print(f"Row counts differ for: {', '.join(mismatches)}")
        return 1
    print(f"All {len(FILES)} tables loaded into {DB_PATH.relative_to(ROOT)}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
