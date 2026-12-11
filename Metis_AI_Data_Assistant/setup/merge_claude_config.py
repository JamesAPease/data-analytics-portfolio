"""Add (or update) the metis-data connector in Claude Desktop's config file,
keeping every other setting. Makes a timestamped backup first.

Usage: python merge_claude_config.py <config_path> <python_exe> <server_script>
The SQL password and driver are read from the METIS_SQL_PASSWORD and
METIS_SQL_DRIVER environment variables.
"""
import datetime as dt
import json
import os
import shutil
import sys
from pathlib import Path


def main() -> int:
    config_path, python_exe, server_script = (Path(sys.argv[1]), sys.argv[2], sys.argv[3])
    password = os.environ.get("METIS_SQL_PASSWORD", "")
    if not password:
        print("ERROR: METIS_SQL_PASSWORD is not set.")
        return 1

    config = {}
    if config_path.exists() and config_path.stat().st_size > 0:
        try:
            config = json.loads(config_path.read_text(encoding="utf-8-sig"))
        except json.JSONDecodeError as e:
            print(f"ERROR: the existing config is not valid JSON ({e}). Nothing was changed.")
            return 1
        stamp = dt.datetime.now().strftime("%Y%m%d-%H%M%S")
        backup = config_path.with_name(f"claude_desktop_config.backup-{stamp}.json")
        shutil.copy2(config_path, backup)
        print(f"Backup saved: {backup}")
    else:
        config_path.parent.mkdir(parents=True, exist_ok=True)

    config.setdefault("mcpServers", {})
    config["mcpServers"]["metis-data"] = {
        "command": python_exe,
        "args": [server_script],
        "env": {
            "METIS_SQL_SERVER": "yourserver.database.windows.net",
            "METIS_SQL_DATABASE": "FinanceDW",
            "METIS_SQL_USER": "ai_reader",
            "METIS_SQL_PASSWORD": password,
            "METIS_SQL_DRIVER": os.environ.get("METIS_SQL_DRIVER", "ODBC Driver 18 for SQL Server"),
            "METIS_SQL_TRUST_CERT": "no",
            "METIS_MAX_ROWS": "500",
            "METIS_QUERY_TIMEOUT": "30",
        },
    }
    config_path.write_text(json.dumps(config, indent=2), encoding="utf-8")
    print(f"Connector added to: {config_path}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
