"""
Metis AI data assistant - read-only SQL Server connector (MCP server)

Lets an AI chat app (Claude Desktop, or any MCP-compatible client) answer
questions from the curated views in the `ai` schema of the company's SQL Server.

Safety layers (defence in depth):
  1. The SQL login it uses (ai_reader) can only SELECT from the `ai` schema.
  2. This script rejects anything that is not a single SELECT / WITH statement.
  3. Every query has a row cap and a timeout.
  4. Every query is written to a CSV log.

Configuration is read from environment variables (set them in
claude_desktop_config.json - see config/claude_desktop_config.example.json):

  METIS_SQL_SERVER        e.g. "SQLSERVER01" or "SQLSERVER01\\INSTANCE"   (required)
  METIS_SQL_DATABASE      e.g. "FinanceDW"                                 (required)
  METIS_SQL_USER          SQL login, e.g. "ai_reader"   (omit to use Windows auth)
  METIS_SQL_PASSWORD      password for METIS_SQL_USER
  METIS_SQL_DRIVER        default "ODBC Driver 18 for SQL Server"
  METIS_SQL_TRUST_CERT    "yes" to trust a self-signed server certificate (default "yes")
  METIS_AI_SCHEMA         default "ai"
  METIS_MAX_ROWS          default 500
  METIS_QUERY_TIMEOUT     seconds, default 30
  METIS_DICTIONARY_PATH   path to data_dictionary.md (default: next to this file)
  METIS_QUERY_LOG         path to the query log CSV (default: next to this file)
"""

from __future__ import annotations

import csv
import datetime as dt
import decimal
import os
import re
import time
from pathlib import Path
from typing import Any, Callable

from mcp.server.fastmcp import FastMCP

HERE = Path(__file__).resolve().parent

AI_SCHEMA = os.environ.get("METIS_AI_SCHEMA", "ai")
MAX_ROWS = int(os.environ.get("METIS_MAX_ROWS", "500"))
QUERY_TIMEOUT = int(os.environ.get("METIS_QUERY_TIMEOUT", "30"))
DICTIONARY_PATH = Path(os.environ.get("METIS_DICTIONARY_PATH", HERE / "data_dictionary.md"))
QUERY_LOG = Path(os.environ.get("METIS_QUERY_LOG", HERE / "query_log.csv"))

INSTRUCTIONS = f"""
You are the Example Restaurant Group data assistant. Example Restaurant Group operates several restaurant concepts:
Burgers (companies Example Foods West, Central and Pacific), Tacos (company Example
Foods Corporation), plus closed Pizza and Coffee stores. Break results out by concept.

How to work:
1. At the start of a conversation, call get_data_dictionary to learn the company's definitions.
2. Call list_views, then describe_view on the views you need. Only views in the
   `{AI_SCHEMA}` schema exist for you.
3. Write T-SQL (SQL Server dialect) and call run_query. Aggregate in SQL; results are
   capped at {MAX_ROWS} rows.
4. In every answer, show the SQL you ran and state any assumption (date range,
   company, which stores were included).
5. Never estimate or invent a number. If the data can't answer the question, say so
   and say which data would be needed.
""".strip()

mcp = FastMCP("metis-data", instructions=INSTRUCTIONS)


# --------------------------------------------------------------------------- #
# Database connection
# --------------------------------------------------------------------------- #
def _odbc_value(value: str) -> str:
    """Wrap a value in braces so characters like ; { } = in passwords or
    names don't break the connection string."""
    return "{" + value.replace("}", "}}") + "}"


def _connection_string() -> str:
    server = os.environ.get("METIS_SQL_SERVER")
    database = os.environ.get("METIS_SQL_DATABASE")
    if not server or not database:
        raise RuntimeError("Set METIS_SQL_SERVER and METIS_SQL_DATABASE in the MCP config.")
    driver = os.environ.get("METIS_SQL_DRIVER", "ODBC Driver 18 for SQL Server")
    trust = os.environ.get("METIS_SQL_TRUST_CERT", "yes")
    parts = [
        f"DRIVER={{{driver}}}",
        f"SERVER={server}",
        f"DATABASE={_odbc_value(database)}",
        f"TrustServerCertificate={trust}",
        "ApplicationIntent=ReadOnly",
        "APP=Metis AI Assistant",
    ]
    user = os.environ.get("METIS_SQL_USER")
    if user:
        parts += [f"UID={_odbc_value(user)}", f"PWD={_odbc_value(os.environ.get('METIS_SQL_PASSWORD', ''))}"]
    else:
        parts.append("Trusted_Connection=yes")
    return ";".join(parts) + ";"


def _default_connect():
    import pyodbc  # imported here so the validator can be tested without ODBC installed

    conn = pyodbc.connect(_connection_string(), autocommit=True, timeout=15)
    conn.timeout = QUERY_TIMEOUT  # per-query timeout in seconds
    return conn


# Tests swap this for a SQLite connection.
connect: Callable[[], Any] = _default_connect


# --------------------------------------------------------------------------- #
# SQL validation
# --------------------------------------------------------------------------- #
FORBIDDEN = {
    "INSERT", "UPDATE", "DELETE", "MERGE", "DROP", "ALTER", "CREATE", "TRUNCATE",
    "EXEC", "EXECUTE", "GRANT", "REVOKE", "DENY", "INTO", "OPENROWSET", "OPENQUERY",
    "OPENDATASOURCE", "OPENXML", "BULK", "BACKUP", "RESTORE", "SHUTDOWN", "DBCC",
    "WAITFOR", "KILL", "RECONFIGURE", "USE", "DECLARE", "SET",
}


def _strip_comments_and_literals(sql: str) -> str:
    """Remove comments, string literals and [bracketed] identifiers so keyword
    checks only look at real SQL words (a column named [Update Date] is fine)."""
    sql = re.sub(r"/\*.*?\*/", " ", sql, flags=re.S)       # block comments
    sql = re.sub(r"--[^\n]*", " ", sql)                     # line comments
    sql = re.sub(r"N?'(?:[^']|'')*'", " '' ", sql)          # string literals
    sql = re.sub(r"\[[^\]]*\]", " [x] ", sql)                # bracketed identifiers
    sql = re.sub(r'"[^"]*"', ' "x" ', sql)                   # quoted identifiers
    return sql


def validate_sql(sql: str) -> str:
    """Return the cleaned query, or raise ValueError explaining why it's refused."""
    if not sql or not sql.strip():
        raise ValueError("Empty query.")
    cleaned = sql.strip().rstrip(";").strip()
    bare = _strip_comments_and_literals(cleaned)

    if ";" in bare:
        raise ValueError("Only one statement is allowed per query.")
    first = re.match(r"\s*(\w+)", bare)
    if not first or first.group(1).upper() not in ("SELECT", "WITH"):
        raise ValueError("Only SELECT queries (optionally starting with WITH) are allowed.")

    words = {w.upper() for w in re.findall(r"[A-Za-z_][A-Za-z0-9_]*", bare)}
    blocked = sorted(words & FORBIDDEN)
    if blocked:
        raise ValueError(f"Query refused: contains {', '.join(blocked)}. This connector is read-only.")
    if re.search(r"\b(xp_|sp_)\w*", bare, flags=re.I):
        raise ValueError("Query refused: system procedures are not allowed.")
    return cleaned


# --------------------------------------------------------------------------- #
# Helpers
# --------------------------------------------------------------------------- #
def _json_safe(value: Any) -> Any:
    if isinstance(value, decimal.Decimal):
        return float(value)
    if isinstance(value, (dt.datetime, dt.date, dt.time)):
        return value.isoformat()
    if isinstance(value, (bytes, bytearray)):
        return "<binary>"
    return value


def _log(sql: str, status: str, rows: int, seconds: float, note: str = "") -> None:
    try:
        new = not QUERY_LOG.exists()
        with QUERY_LOG.open("a", newline="", encoding="utf-8") as f:
            w = csv.writer(f)
            if new:
                w.writerow(["timestamp", "status", "rows", "seconds", "note", "sql"])
            w.writerow([dt.datetime.now().isoformat(timespec="seconds"), status, rows,
                        round(seconds, 2), note, " ".join(sql.split())])
    except OSError:
        pass  # logging must never break an answer


def _fetch(sql: str, params: tuple = ()) -> tuple[list[str], list[list[Any]], bool]:
    conn = connect()
    try:
        cur = conn.cursor()
        cur.execute(sql, params)
        columns = [c[0] for c in cur.description] if cur.description else []
        raw = cur.fetchmany(MAX_ROWS + 1)
        truncated = len(raw) > MAX_ROWS
        rows = [[_json_safe(v) for v in r] for r in raw[:MAX_ROWS]]
        return columns, rows, truncated
    finally:
        conn.close()


# --------------------------------------------------------------------------- #
# Tools the AI can call
# --------------------------------------------------------------------------- #
@mcp.tool()
def get_data_dictionary() -> str:
    """The company's business definitions: metrics, fiscal calendar, company and store
    mapping, and known data quirks. Read this before answering data questions."""
    # The current version lives in SQL (ai.metis_dictionary, newest row wins), so
    # the administrator can update it for every user at once. The local file is a fallback.
    try:
        _, rows, _ = _fetch(f"SELECT TOP 1 content FROM {AI_SCHEMA}.metis_dictionary ORDER BY id DESC")
        if rows and rows[0][0]:
            return rows[0][0]
    except Exception:
        pass
    if DICTIONARY_PATH.exists():
        return DICTIONARY_PATH.read_text(encoding="utf-8")
    return "No data dictionary found. Ask the user to define any business term you're unsure of."


@mcp.tool()
def list_views() -> dict:
    """List the curated views the assistant may query, with their descriptions."""
    sql = """
        SELECT s.name + '.' + v.name AS view_name,
               CAST(ep.value AS nvarchar(4000)) AS description
        FROM sys.views v
        JOIN sys.schemas s ON s.schema_id = v.schema_id
        LEFT JOIN sys.extended_properties ep
               ON ep.major_id = v.object_id AND ep.minor_id = 0 AND ep.name = 'MS_Description'
        WHERE s.name = ?
        ORDER BY v.name
    """
    columns, rows, _ = _fetch(sql, (AI_SCHEMA,))
    return {"views": [dict(zip(columns, r)) for r in rows]}


@mcp.tool()
def describe_view(view_name: str) -> dict:
    """Columns, data types and column descriptions for one view, e.g. 'ai.vw_store_weekly_financials'."""
    name = view_name.split(".")[-1].strip("[]")
    sql = """
        SELECT c.name AS column_name,
               t.name AS data_type,
               CAST(ep.value AS nvarchar(4000)) AS description
        FROM sys.views v
        JOIN sys.schemas s ON s.schema_id = v.schema_id
        JOIN sys.columns c ON c.object_id = v.object_id
        JOIN sys.types t ON t.user_type_id = c.user_type_id
        LEFT JOIN sys.extended_properties ep
               ON ep.major_id = v.object_id AND ep.minor_id = c.column_id AND ep.name = 'MS_Description'
        WHERE s.name = ? AND v.name = ?
        ORDER BY c.column_id
    """
    columns, rows, _ = _fetch(sql, (AI_SCHEMA, name))
    if not rows:
        return {"error": f"No view named {AI_SCHEMA}.{name}. Call list_views to see what exists."}
    return {"view": f"{AI_SCHEMA}.{name}", "columns": [dict(zip(columns, r)) for r in rows]}


@mcp.tool()
def run_query(sql: str) -> dict:
    """Run one read-only T-SQL SELECT against the curated views and return the rows.
    Aggregate in SQL where possible; results are capped."""
    start = time.time()
    try:
        cleaned = validate_sql(sql)
    except ValueError as e:
        _log(sql, "refused", 0, time.time() - start, str(e))
        return {"error": str(e), "sql": sql}
    try:
        columns, rows, truncated = _fetch(cleaned)
    except Exception as e:  # surface DB errors to the AI so it can fix its query
        _log(cleaned, "error", 0, time.time() - start, str(e)[:300])
        return {"error": f"Database error: {e}", "sql": cleaned}
    _log(cleaned, "ok", len(rows), time.time() - start, "truncated" if truncated else "")
    result = {"sql": cleaned, "columns": columns, "rows": rows, "row_count": len(rows)}
    if truncated:
        result["note"] = (f"Only the first {MAX_ROWS} rows are shown. "
                          "Aggregate or filter the query to see a complete answer.")
    return result


if __name__ == "__main__":
    mcp.run()
