import duckdb

from load_raw import load_table, read_header_and_count


def test_multiline_record_counts_once(tmp_path):
    # A quoted line break must not be counted as an extra row, by either counter.
    path = tmp_path / "reviews.csv"
    path.write_bytes(b'id,comment\n1,"good\nproduct"\n2,ok\n')  # bytes: no \r\n on Windows

    header, csv_rows = read_header_and_count(path)
    con = duckdb.connect()
    con.execute("create schema raw")

    assert header == ["id", "comment"]
    assert csv_rows == 2
    assert load_table(con, path, "reviews") == 2
    assert con.execute("select comment from raw.reviews where id = '1'").fetchone()[0] == "good\nproduct"
