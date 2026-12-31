# Metis: A Read-Only AI Data Assistant for SQL Server

**Context / Problem**
Leadership at a 200+ location restaurant franchisee wanted to ask plain-English questions about the business ("Which 10 stores had the highest food cost % this year?") without waiting on a dashboard change or an analyst. The company was weighing an all-in-one AI platform and a new data engineering hire. The open question was whether an AI could answer reliably from the existing SQL Server, safely, without a data lake or new infrastructure.

**My Role**
Designed and built the proof of concept end to end: database security, the SQL views, the business definitions the AI follows, the Python connector, deployment scripts, and the pilot scoring method.

> This is a portfolio version. The company, brand and server names, store counts, and people are replaced with fictional values. The SQL, connector and scripts are otherwise the real design.

## How It Works

![Metis architecture: SQL data and SharePoint documents feed an AI assistant that answers in plain English](metis_architecture.png)

The SQL path in detail:

```mermaid
flowchart LR
    U[Executive asks a question<br/>in Claude Desktop] --> AI[AI model]
    AI -->|MCP tool calls| C[metis_server.py<br/>Python connector]
    C -->|1. read definitions| D[(ai.metis_dictionary)]
    C -->|2. discover views| V[ai.vw_* views<br/>with column descriptions]
    C -->|3. validated SELECT| V
    V --> B[(dbo base tables<br/>11 yearly GL tables,<br/>stores, chart of accounts)]
    C --> L[query_log.csv]
```

1. **The AI reads the business rules first.** A data dictionary defines what people mean by "sales", "labor %", "net food cost" and "EBITDA", so answers match the Power BI measures leadership already trusts.
2. **It only sees curated views.** Two views in an `ai` schema flatten the raw tables into one clean, documented shape. Every view and column carries a description stored in the database, which the AI reads before writing a query.
3. **It writes T-SQL, and the connector checks it before it runs.** Results are capped, timed out, and logged.

### Added Since the First Version

- **SharePoint documents.** The assistant is also connected to SharePoint, so it can draw on standard operating procedures and other company documents alongside the financial data. This supports stronger SOP documentation across departments.
- **Daily sales.** A daily sales view now sits next to the monthly GL view.

These additions are described here for context. The code in this folder covers the original SQL connector and its two views.

## Safety: Defense in Depth

The AI gets read access to financial data, so no single control is trusted on its own:

| Layer | What it does |
|---|---|
| **Database permissions** | A dedicated `ai_reader` login can `SELECT` from the `ai` schema only. Direct reads of `dbo` and every write, execute or schema change are explicitly denied. Ownership chaining lets it read *through* the views without touching the tables. |
| **SQL validation** | The connector rejects anything that isn't a single `SELECT`/`WITH` statement: no `INSERT`, `DROP`, `EXEC`, `INTO`, `OPENROWSET`, `WAITFOR`, system procedures, or stacked statements. Comments, string literals and `[bracketed names]` are stripped first, so a column named `[Update Date]` doesn't trigger a false refusal. |
| **Limits** | Row cap (500) and per-query timeout (30 s). The AI is told when results are cut off so it aggregates instead of guessing. |
| **Audit log** | Every query, refused or run, is written to a CSV with its status, row count and duration. |
| **Answer rules** | The AI must show the SQL it ran, state its assumptions, and say "the data can't answer this" rather than estimate. |

## The SQL

[`sql/02_create_ai_views.sql`](sql/02_create_ai_views.sql) is the core of the project.

- **Unpivots 11 years of wide tables.** The source stores each year as its own table with one column per month (`[1/31/2024]`, `[2/29/2024]`, …). The view uses `CROSS APPLY (VALUES …)` to turn 132 month columns across 11 tables into one long fact: store × GL account × month.
- **Pre-joins the context the AI needs**: store, company, brand, status, district manager, director of operations, GL description and category. The AI rarely has to write a join.
- **Cleans as it goes**: casts float IDs to integers, strips line breaks from store names, and drops zero-amount placeholder rows, which make up most of the source data.
- **Documents itself**: idempotent `sp_addextendedproperty`/`sp_updateextendedproperty` blocks attach a description to every view and important column. The connector reads these through `sys.extended_properties`.
- **Ships with its own checks**: row counts by year, orphaned stores and accounts, uncategorized GL money, a tie-out to Power BI, and a permissions test run as `ai_reader`.

The data dictionary is published *into* SQL ([`setup/build_dictionary_sql.py`](setup/build_dictionary_sql.py) encodes it as a UTF-16 hex literal so it survives copy and paste into SSMS). Every user's assistant picks up a change on their next question, and old versions stay as history for rollback.

## Testing and Deployment

- **21 automated tests** run against an in-memory SQLite database, so no SQL Server is needed. They cover allowed reads, refused writes and injection tricks, the row cap, logging, database errors, and the dictionary fallback.
- **One-command setup** for an executive's PC ([Windows PowerShell](setup/setup_metis.ps1) and [macOS](setup/setup_metis_mac.sh)). The script checks the ODBC driver, installs Python if needed, runs the tests, verifies the database login (and explains a firewall block in plain English), then merges the connector into Claude Desktop's config with a timestamped backup. Running it twice is safe.
- **Pilot scorecard** ([`templates/pilot_scorecard.csv`](templates/pilot_scorecard.csv)): 25 real leadership questions, each AI answer compared with the Power BI answer. When an answer is wrong, the view or the dictionary gets fixed, not the question.

```bash
cd connector
pip install -r requirements.txt
python -m pytest test_metis_server.py -q     # 21 passed
```

Full deployment steps are in [SETUP.md](SETUP.md).

## Technology

T-SQL (Azure SQL Database), Python, Model Context Protocol (MCP), pyodbc, pytest, PowerShell, Bash, Claude Desktop

## What I'd Improve

- **Consolidate the yearly tables.** One table per year forces a `UNION ALL` block per year and a manual edit every January. A single long-format fact table, or generating the view from `INFORMATION_SCHEMA`, would remove that step.
- **Treat keyword validation as a backstop, not the control.** The denied permissions on `ai_reader` are what actually protect the data. The validator mainly gives the AI fast, readable feedback.
- **Add budget and weekly data** once the monthly P&L answers consistently match Power BI in the pilot.

## What This Demonstrates

Analytics engineering (secure, documented semantic views over messy source tables), applied AI integration, security thinking, and turning a vague executive ask into a tested, deployable pilot with a clear go/no-go measure.
