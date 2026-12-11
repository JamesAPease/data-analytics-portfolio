"""Turn data_dictionary.md into a SQL script that publishes it to every Metis user.

Usage (Anaconda Prompt, from the kit folder):
    python setup\\build_dictionary_sql.py
    python setup\\build_dictionary_sql.py C:\\path\\to\\data_dictionary.md

Writes sql\\03_publish_dictionary.sql. Open it in SSMS on FinanceDW and
press F5. The connector always reads the newest row, so every user gets the new
version on their next question. Older versions stay in the table as history.
"""
import datetime as dt
import sys
from pathlib import Path

KIT = Path(__file__).resolve().parent.parent
source = Path(sys.argv[1]) if len(sys.argv) > 1 else KIT / "connector" / "data_dictionary.md"
target = KIT / "sql" / "03_publish_dictionary.sql"

text = source.read_text(encoding="utf-8-sig").strip()
# Encode as UTF-16LE hex: one line, no quotes or line breaks, so SSMS can't split
# or truncate it. SQL Server decodes it back to the exact text with CONVERT.
hex_literal = "0x" + text.encode("utf-16-le").hex().upper()
stamp = dt.datetime.now().strftime("%Y-%m-%d %H:%M")

sql = f"""/* ===========================================================================
   Publish the Metis data dictionary  (generated {stamp} from {source.name})
   Run in SSMS: right-click FinanceDW > New Query, paste, F5.
   Every Metis user gets this version on their next question.
   To roll back: DELETE FROM ai.metis_dictionary WHERE id = (SELECT MAX(id) FROM ai.metis_dictionary);
   =========================================================================== */
GO
IF OBJECT_ID('ai.metis_dictionary') IS NULL
    CREATE TABLE ai.metis_dictionary (
        id            int IDENTITY(1, 1) PRIMARY KEY,
        content       nvarchar(max) NOT NULL,
        published_at  datetime2(0)  NOT NULL DEFAULT SYSUTCDATETIME(),
        published_by  sysname       NOT NULL DEFAULT SUSER_SNAME()
    );
GO

-- The dictionary text, encoded so it survives copy/paste. The check below shows its first line.
INSERT INTO ai.metis_dictionary (content) VALUES (CONVERT(nvarchar(max), {hex_literal}));
GO

-- Check: newest version on top
SELECT TOP 5 id, published_at, published_by, LEN(content) AS characters,
       LEFT(content, 60) AS starts_with
FROM ai.metis_dictionary
ORDER BY id DESC;
"""
target.write_text(sql, encoding="utf-8")
print(f"Wrote {target} ({len(text):,} characters). Run it in SSMS to publish.")
