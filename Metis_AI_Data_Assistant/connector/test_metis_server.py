"""Run with:  python -m pytest test_metis_server.py -q
Tests the read-only guard and the query tool against an in-memory SQLite
database, so they run without SQL Server."""

import sqlite3

import pytest

import metis_server as srv


@pytest.mark.parametrize("sql", [
    "SELECT * FROM ai.vw_store_weekly_financials",
    "select top 10 store_number from ai.vw_store_weekly_financials;",
    "WITH x AS (SELECT 1 AS a) SELECT a FROM x",
    "SELECT [Update Date], 'please delete me' AS note FROM ai.v",   # keywords inside names/strings are fine
    "-- weekly sales\nSELECT SUM(net_sales) FROM ai.v",
])
def test_allows_reads(sql):
    assert srv.validate_sql(sql)


@pytest.mark.parametrize("sql", [
    "DELETE FROM ai.v",
    "UPDATE ai.v SET x = 1",
    "SELECT * INTO #t FROM ai.v",
    "SELECT 1; DROP TABLE dbo.Stores",
    "EXEC xp_cmdshell 'dir'",
    "SELECT * FROM OPENROWSET('SQLNCLI', 'x', 'y')",
    "WITH x AS (SELECT 1 a) DELETE FROM ai.v",
    "SELECT 1 WAITFOR DELAY '00:01'",
    "TRUNCATE TABLE ai.v",
    "",
])
def test_refuses_writes_and_tricks(sql):
    with pytest.raises(ValueError):
        srv.validate_sql(sql)


@pytest.fixture
def fake_db(monkeypatch, tmp_path):
    def connect():
        conn = sqlite3.connect(":memory:")
        conn.execute("CREATE TABLE v (store TEXT, sales REAL)")
        conn.executemany("INSERT INTO v VALUES (?, ?)", [(f"S{i}", i * 10.0) for i in range(1200)])
        return conn
    monkeypatch.setattr(srv, "connect", connect)
    monkeypatch.setattr(srv, "QUERY_LOG", tmp_path / "log.csv")
    return tmp_path


def test_run_query_returns_rows(fake_db):
    out = srv.run_query("SELECT store, sales FROM v WHERE store = 'S3'")
    assert out["columns"] == ["store", "sales"]
    assert out["rows"] == [["S3", 30.0]]
    assert "note" not in out


def test_run_query_caps_rows(fake_db):
    out = srv.run_query("SELECT * FROM v")
    assert out["row_count"] == srv.MAX_ROWS
    assert "Only the first" in out["note"]


def test_refused_query_is_logged_not_run(fake_db):
    out = srv.run_query("DELETE FROM v")
    assert "Only SELECT" in out["error"]
    log = (fake_db / "log.csv").read_text()
    assert "refused" in log


def test_db_error_is_returned(fake_db):
    out = srv.run_query("SELECT nope FROM missing_table")
    assert out["error"].startswith("Database error")


def test_dictionary_prefers_sql(monkeypatch):
    monkeypatch.setattr(srv, "_fetch", lambda sql, params=(): (["content"], [["# From SQL"]], False))
    assert srv.get_data_dictionary() == "# From SQL"


def test_dictionary_falls_back_to_file(monkeypatch, tmp_path):
    def broken(sql, params=()):
        raise RuntimeError("no table")
    monkeypatch.setattr(srv, "_fetch", broken)
    f = tmp_path / "dict.md"
    f.write_text("# From file", encoding="utf-8")
    monkeypatch.setattr(srv, "DICTIONARY_PATH", f)
    assert srv.get_data_dictionary() == "# From file"
