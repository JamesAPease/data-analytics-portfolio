#!/bin/bash
# Metis (AI data assistant) - one-time setup for a Mac.
#
# HOW TO RUN
#   1. Quit Claude Desktop (Claude menu > Quit, or Cmd+Q).
#   2. Open Terminal and run (adjust the path to where the kit folder is):
#        bash ~/Downloads/metis/setup/setup_metis_mac.sh
#   3. Enter the ai_reader password when asked. Then open Claude Desktop.
#
# WHAT IT DOES
#   1. Checks for ODBC Driver 18 (or 17) for SQL Server
#   2. Finds Python 3.10+ (installs Python 3.12 with Homebrew if needed)
#   3. Copies the connector to ~/Metis/connector
#   4. Creates ~/Metis/venv, installs the requirements, runs the tests
#   5. Tests the ai_reader login against FinanceDW
#   6. Adds the connector to Claude Desktop's config (backup made first)
#
# Safe to run again.

set -u
KIT="$(cd "$(dirname "$0")/.." && pwd)"
ROOT="$HOME/Metis"
CONN="$ROOT/connector"
VENV="$ROOT/venv"
VENV_PY="$VENV/bin/python"
SERVER="yourserver.database.windows.net"
DATABASE="FinanceDW"
CONFIG_DIR="$HOME/Library/Application Support/Claude"
CONFIG="$CONFIG_DIR/claude_desktop_config.json"

step() { printf '\n\033[36m== %s\033[0m\n' "$1"; }
ok()   { printf '   \033[32mOK\033[0m  %s\n' "$1"; }
fail() { printf '\n\033[31mSTOPPED: %s\033[0m\n' "$1"; unset METIS_SQL_PASSWORD; exit 1; }

[ -f "$KIT/connector/metis_server.py" ] || fail "Can't find the connector next to this script. Run it from inside the kit's setup folder."

# Homebrew lives in different places on Apple Silicon and Intel Macs
for b in /opt/homebrew/bin /usr/local/bin; do
  [ -d "$b" ] && case ":$PATH:" in *":$b:"*) ;; *) PATH="$b:$PATH" ;; esac
done
export PATH

# --- Claude must be closed, or it may overwrite the config on exit -----------
while pgrep -xq Claude; do
  printf '\n\033[33mClaude Desktop is running. Quit it (Cmd+Q).\033[0m\n'
  read -r -p 'Press Enter once Claude is closed ' _
done

# --- 1. ODBC driver ------------------------------------------------------------
step '1/6  Checking the SQL Server ODBC driver'
DRIVERS="$(odbcinst -q -d 2>/dev/null || true)"
if   printf '%s' "$DRIVERS" | grep -q 'ODBC Driver 18 for SQL Server'; then DRIVER='ODBC Driver 18 for SQL Server'
elif printf '%s' "$DRIVERS" | grep -q 'ODBC Driver 17 for SQL Server'; then DRIVER='ODBC Driver 17 for SQL Server'
else
  fail "ODBC Driver 18 for SQL Server not found. Install it with Homebrew in Terminal:
         brew tap microsoft/mssql-release https://github.com/Microsoft/homebrew-mssql-release
         HOMEBREW_ACCEPT_EULA=Y brew install msodbcsql18
         Then run this script again. (No Homebrew? Install it first from https://brew.sh)"
fi
ok "$DRIVER"

# --- 2. Python -----------------------------------------------------------------
step '2/6  Finding Python 3.10 or newer'
find_python() {
  for exe in python3.13 python3.12 python3.11 python3.10 \
             /Library/Frameworks/Python.framework/Versions/3.1[0-9]/bin/python3 python3; do
    if command -v "$exe" >/dev/null 2>&1 &&
       [ "$("$exe" -c 'import sys; print(int(sys.version_info >= (3, 10)))' 2>/dev/null)" = "1" ]; then
      command -v "$exe"; return 0
    fi
  done
  return 1
}
PY="$(find_python)"
if [ -z "$PY" ]; then
  if command -v brew >/dev/null 2>&1; then
    echo '   Python 3.10+ not found. Installing Python 3.12 with Homebrew (a few minutes)...'
    brew install python@3.12 || true
    PY="$(find_python)"
  fi
  [ -n "$PY" ] || fail "Python 3.10+ not found. Install Python 3.12 from https://www.python.org/downloads/macos/ then run this script again."
fi
ok "$PY"

# --- 3. Copy the connector ------------------------------------------------------
step "3/6  Copying the connector to $CONN"
mkdir -p "$CONN" || fail "Could not create $CONN"
for f in metis_server.py data_dictionary.md requirements.txt test_metis_server.py; do
  cp -f "$KIT/connector/$f" "$CONN/" || fail "Could not copy $f"
done
ok 'Connector files copied'

# --- 4. Python environment ------------------------------------------------------
step '4/6  Creating the Python environment and installing packages'
[ -x "$VENV_PY" ] || "$PY" -m venv "$VENV" || fail 'Could not create the Python environment.'
"$VENV_PY" -m pip install --quiet --disable-pip-version-check -r "$CONN/requirements.txt" \
  || fail 'Package install failed. Check the internet connection and run again.'
"$VENV_PY" -m pytest "$CONN/test_metis_server.py" -q -p no:cacheprovider \
  || fail 'The connector tests failed. Send a screenshot to the Metis administrator.'
ok 'Packages installed and tests passed'

# --- 5. Database login test -----------------------------------------------------
step '5/6  Testing the read-only database login'
read -r -s -p 'ai_reader password (nothing shows as you type): ' METIS_SQL_PASSWORD; echo
export METIS_SQL_PASSWORD METIS_SQL_SERVER="$SERVER" METIS_SQL_DATABASE="$DATABASE" \
       METIS_SQL_USER='ai_reader' METIS_SQL_DRIVER="$DRIVER" METIS_SQL_TRUST_CERT='no' \
       METIS_QUERY_LOG="${TMPDIR:-/tmp}/metis_setup_test_log.csv" METIS_CONN="$CONN"
"$VENV_PY" - <<'PYEOF'
import os, sys
sys.path.insert(0, os.environ['METIS_CONN'])
import metis_server as s
try:
    views = s.list_views()['views']
except Exception as e:
    msg = str(e)
    print('ERROR:', msg[:300])
    if '18456' in msg:
        print('HINT: Login failed - the password is wrong.')
    elif '40615' in msg or 'not allowed to access the server' in msg:
        print('HINT: This Mac is blocked by the Azure SQL firewall. Add its IP address in the Azure portal (your server > Networking).')
    elif "Can't open lib" in msg or 'file not found' in msg:
        print('HINT: The ODBC driver is registered but could not be loaded. Reinstall it: HOMEBREW_ACCEPT_EULA=Y brew reinstall msodbcsql18')
    sys.exit(1)
print('Views found:', ', '.join(v['view_name'] for v in views))
sys.exit(0 if views else 1)
PYEOF
[ $? -eq 0 ] || fail 'Database test failed (see the message above). Nothing was added to Claude yet.'
ok 'Connected to FinanceDW as ai_reader'

# --- 6. Claude Desktop config ---------------------------------------------------
step '6/6  Adding Metis to Claude Desktop'
[ -d "$CONFIG_DIR" ] || fail 'Claude Desktop settings folder not found. Install Claude Desktop, open it once and sign in, quit it, then run this script again.'
"$VENV_PY" "$KIT/setup/merge_claude_config.py" "$CONFIG" "$VENV_PY" "$CONN/metis_server.py" \
  || fail 'Could not update the Claude config (see the message above).'
unset METIS_SQL_PASSWORD
ok "Config updated: $CONFIG"

printf '\n\033[32mSetup complete.\033[0m\n'
echo 'Open Claude Desktop, start a new chat, and ask: "What views do you have access to?"'
echo 'Click Allow when Claude asks to use the metis-data tools.'
