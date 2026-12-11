# Metis setup and deployment guide

A read-only connector that lets an AI chat app answer plain-English questions
from curated views on the company's SQL Server. No data lake, no new servers.

```
metis/
├── sql/
│   ├── 01_create_ai_schema_and_reader.sql   schema "ai" + read-only login "ai_reader"
│   ├── 02_create_ai_views.sql               GL actuals view (FY2016-26) + stores view
│   └── 03_publish_dictionary.sql            publishes the data dictionary to all users (generated)
├── connector/
│   ├── metis_server.py                   the MCP server (4 tools, read-only guard, row cap, query log)
│   ├── data_dictionary.md                   Company definitions the AI reads first (fill in the TODOs)
│   ├── test_metis_server.py              tests for the read-only guard (run without SQL Server)
│   └── requirements.txt
├── setup/
│   ├── setup_metis.ps1                     one-command setup for a Windows PC
│   ├── setup_metis_mac.sh                  one-command setup for a Mac
│   ├── build_dictionary_sql.py             turns data_dictionary.md into 03_publish_dictionary.sql
│   └── merge_claude_config.py              adds Metis to Claude's config safely
├── config/
│   └── claude_desktop_config.example.json   paste into Claude Desktop's config
└── templates/
    └── pilot_scorecard.csv                  25 questions, AI answer vs Power BI answer
```

## Before you start
- **Approval**: leadership/IT OK to send query results to the AI provider, on a
  business plan whose terms exclude training on your data.
- **A Windows PC** that can reach the SQL Server (your work machine is fine for the pilot).
- **Python 3.11+**: python.org, tick "Add to PATH".
- **Microsoft ODBC Driver 18 for SQL Server**: Microsoft download page. You likely have it already from SSMS/Power BI work; check in "ODBC Data Sources (64-bit)" > Drivers.
- **Claude Desktop** (or another MCP-capable chat app).

## Step 1: Database (about 30 min)
1. In SSMS, right-click **FinanceDW** > New Query (Azure SQL doesn't allow `USE`). Open `sql/01_create_ai_schema_and_reader.sql`, set the password, run it.
2. In a query window on FinanceDW, run `sql/02_create_ai_views.sql`. Then run the 4 checks at the bottom.
   Check each view's totals against a Power BI page before moving on. **If the view is wrong, the AI is wrong.**

## Step 2: Connector (about 20 min)
```powershell
mkdir C:\Metis
# copy the "connector" folder to C:\Metis\connector
cd C:\Metis
python -m venv venv
venv\Scripts\pip install -r connector\requirements.txt
venv\Scripts\python -m pytest connector\test_metis_server.py -q    # expect: 19 passed
```

## Step 3: Data dictionary (1-2 hours, the most valuable hour of the pilot)
Fill in every TODO in `connector\data_dictionary.md`: fiscal calendar, what "sales" and
"labor" mean, closed stores, comp stores, refresh timing. Most wrong answers in pilots
trace back to an undefined term.

## Step 4: Connect Claude Desktop (10 min)
1. Claude Desktop > Settings > Developer > Edit Config. This opens `claude_desktop_config.json`
   (`%APPDATA%\Claude\claude_desktop_config.json`).
2. Paste the contents of `config/claude_desktop_config.example.json`, then fill in server, database and password.
   If the file already has an `mcpServers` section, add the `metis-data` block inside it.
3. Fully quit Claude Desktop (system tray > Quit) and reopen it. "metis-data" should show in the tools/connectors menu.
4. Ask: *"What views do you have access to?"* Then: *"Which 10 stores had the highest food cost % last period?"*

Want Windows authentication instead of a SQL password? Remove `METIS_SQL_USER`
and `METIS_SQL_PASSWORD`. The connector then logs in as you, so make sure your own
account is what you want the AI to see (better: ask IT for a dedicated service account).

## Step 5: Run the pilot and score it
- Put real leadership questions in `templates/pilot_scorecard.csv` with the correct answer from Power BI.
- Ask each one fresh, record the result, and fix the **view or the dictionary**, not the question.
- `connector\query_log.csv` records every query the AI ran. Use it to see why an answer went wrong.
- Target: 20 of 25 correct, every answer shows its SQL.

## Setting up Metis on another PC (e.g. an executive's)
The database side is already done; only the PC needs setting up. One script does it.

**Before you start (on that PC):**
- Claude Desktop installed, signed in to that person's own account (business plan), opened once, then **quit** from the tray icon.
- The ai_reader password (from your password manager).
- If the PC is off the office network, its IP address may need adding to the Azure SQL firewall
  (Azure portal > your SQL server > Networking). The script tells you if this is the problem.

**Run it:**
1. Copy the whole `metis` folder to the PC (e.g. to Downloads).
2. Open PowerShell and run (adjust the path):
   ```powershell
   powershell -ExecutionPolicy Bypass -File "$env:USERPROFILE\Downloads\metis\setup\setup_metis.ps1"
   ```
3. Enter the ai_reader password when asked.

The script checks the SQL driver, installs Python 3.12 for that user if it's missing, installs the
connector in `C:\Metis`, runs the tests, checks the database login, and adds Metis to Claude's
config (keeping a timestamped backup). It stops with a plain-English message if anything fails.

**If the driver is missing**, install "ODBC Driver 18 for SQL Server" (x64) from Microsoft's download
page; this needs admin rights. Then run the script again. Running it twice is safe.

**Then:** open Claude Desktop, new chat, ask "What views do you have access to?", click Allow.

### On a Mac
Same idea, different script. Everything installs under `~/Metis`.
1. Claude Desktop installed, signed in, opened once, then quit (Cmd+Q).
2. Copy the kit folder to the Mac's Downloads, open **Terminal**, and run:
   ```bash
   bash ~/Downloads/metis/setup/setup_metis_mac.sh
   ```
3. Enter the ai_reader password when asked.

The Mac needs **ODBC Driver 18 for SQL Server** installed through Homebrew; the script checks and
prints the two install commands if it's missing:
```bash
brew tap microsoft/mssql-release https://github.com/Microsoft/homebrew-mssql-release
HOMEBREW_ACCEPT_EULA=Y brew install msodbcsql18
```
If Python 3.10+ is missing, the script installs Python 3.12 with Homebrew, or tells you to use the
python.org installer.

## Changing Metis for everyone
Everything lives in SQL, so changes reach every user immediately. Nothing is reinstalled on PCs.
- **Views and their descriptions:** edit `sql/02_create_ai_views.sql` (maintenance notes in Section 4) and rerun it.
- **GL categories, stores, DMs, DOs:** update the source tables; the views read them live.
- **The data dictionary:** edit `connector/data_dictionary.md`, run `python setup\build_dictionary_sql.py`
  in Anaconda Prompt, then run the generated `sql/03_publish_dictionary.sql` in SSMS. Each publish is
  kept as a new row, so earlier versions stay as history.
- **The connector itself** (`metis_server.py`) is the only thing that lives on each PC. Changes to it
  are rare; rerun `setup\setup_metis.ps1` on each PC to update.

## Troubleshooting
| Symptom | Fix |
|---|---|
| "Data source name not found" | Driver name in the config doesn't match what's installed. Try `ODBC Driver 17 for SQL Server`. |
| "SSL Provider: certificate chain..." | Keep `METIS_SQL_TRUST_CERT` = `yes`, or ask IT for the server's certificate. |
| Login failed for ai_reader | Server must allow SQL authentication (mixed mode); otherwise use a Windows account. |
| "The SELECT permission was denied" | The view reads a table in a schema owned by someone other than dbo. Ownership chaining breaks; grant on that object or change the owner. |
| Tools don't appear in Claude | Config JSON has a typo (validate it at jsonlint.com) or Claude wasn't fully quit. |

## Phase 2 (Option A) preview
A Microsoft Fabric data agent can use your Power BI semantic models directly, so
answers match dashboards. It needs Fabric capacity, and on-prem SQL data is brought
in with Fabric mirroring through an on-premises data gateway. The views and
data dictionary built here carry straight over: the dictionary becomes the
agent's instructions.
