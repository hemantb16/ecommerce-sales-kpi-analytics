"""Run the compiled analysis queries against DuckDB and print their results.

Run `dbt compile --select analysis` first: dbt replaces {{ ref(...) }} with real table names
and writes the SQL to target/compiled/. Optional argument: part of a file name, e.g. `03`.
"""

import sys
from pathlib import Path

import duckdb

ROOT = Path(__file__).resolve().parent.parent
DB_PATH = ROOT / "data" / "olist.duckdb"
COMPILED = ROOT / "target" / "compiled" / "olist_kpi" / "analysis"


def main() -> int:
    pattern = sys.argv[1] if len(sys.argv) > 1 else ""
    files = sorted(f for f in COMPILED.glob("*.sql") if pattern in f.name)
    if not files:
        print(f"No compiled analysis found in {COMPILED}. Run: dbt compile --select analysis")
        return 1
    with duckdb.connect(str(DB_PATH), read_only=True) as con:
        for f in files:
            print(f"\n=== {f.stem}")
            con.sql(f.read_text(encoding="utf-8")).show(max_rows=100, max_width=200)
    return 0


if __name__ == "__main__":
    sys.exit(main())
