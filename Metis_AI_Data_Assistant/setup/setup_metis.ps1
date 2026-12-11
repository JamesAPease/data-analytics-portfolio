<#
  Metis (AI data assistant) - one-time setup for a new Windows PC.

  HOW TO RUN
    1. Fully quit Claude Desktop (system tray icon > Quit).
    2. Open PowerShell, then run (adjust the path to where the kit folder is):
         powershell -ExecutionPolicy Bypass -File "C:\Path\To\metis\setup\setup_metis.ps1"
    3. Enter the ai_reader password when asked. Then open Claude Desktop.

  WHAT IT DOES
    1. Checks for ODBC Driver 18 (or 17) for SQL Server
    2. Finds Python 3.10+; installs Python 3.12 for this user with winget if missing
    3. Copies the connector to C:\Metis\connector
    4. Creates C:\Metis\venv, installs the requirements, runs the tests
    5. Tests the ai_reader login against FinanceDW
    6. Adds the connector to Claude Desktop's config (backup made first)

  Safe to run again: it overwrites the connector and the config entry,
  nothing else.
#>

$ErrorActionPreference = 'Stop'
$Kit      = Split-Path -Parent $PSScriptRoot
$Root     = 'C:\Metis'
$Conn     = Join-Path $Root 'connector'
$Venv     = Join-Path $Root 'venv'
$VenvPy   = Join-Path $Venv 'Scripts\python.exe'
$Server   = 'yourserver.database.windows.net'
$Database = 'FinanceDW'

function Step($text) { Write-Host "`n== $text" -ForegroundColor Cyan }
function Ok($text)   { Write-Host "   OK  $text" -ForegroundColor Green }
function Fail($text) { Write-Host "`nSTOPPED: $text" -ForegroundColor Red; exit 1 }

if (-not (Test-Path (Join-Path $Kit 'connector\metis_server.py'))) {
    Fail "Can't find the connector next to this script. Run it from inside the kit's setup folder."
}

# --- Claude must be closed, or it may overwrite the config on exit -----------
while (Get-Process -Name 'Claude' -ErrorAction SilentlyContinue) {
    Write-Host "`nClaude Desktop is running. Quit it from the system tray icon (right-click > Quit)." -ForegroundColor Yellow
    Read-Host 'Press Enter once Claude is closed' | Out-Null
}

# --- 1. ODBC driver ------------------------------------------------------------
Step '1/6  Checking the SQL Server ODBC driver'
$drivers = @(Get-OdbcDriver | Select-Object -ExpandProperty Name)
if     ($drivers -contains 'ODBC Driver 18 for SQL Server') { $Driver = 'ODBC Driver 18 for SQL Server' }
elseif ($drivers -contains 'ODBC Driver 17 for SQL Server') { $Driver = 'ODBC Driver 17 for SQL Server' }
else {
    Fail ("No ODBC Driver 17 or 18 for SQL Server found. Install 'ODBC Driver 18 for SQL Server' (x64) from`n" +
          "         https://learn.microsoft.com/sql/connect/odbc/download-odbc-driver-for-sql-server`n" +
          "         then run this script again.")
}
Ok $Driver

# --- 2. Python -----------------------------------------------------------------
Step '2/6  Finding Python 3.10 or newer'
function Find-Python {
    $candidates = @()
    $candidates += @(Get-Command python -All -ErrorAction SilentlyContinue |
                     Where-Object { $_.Source -notlike '*WindowsApps*' } |
                     Select-Object -ExpandProperty Source)
    $candidates += @(Get-ChildItem "$env:LOCALAPPDATA\Programs\Python\Python3*\python.exe",
                                   "C:\Program Files\Python3*\python.exe" -ErrorAction SilentlyContinue |
                     Sort-Object FullName -Descending | Select-Object -ExpandProperty FullName)
    foreach ($exe in $candidates) {
        try {
            $ok = & $exe -c "import sys; print(int(sys.version_info >= (3, 10)))" 2>$null
            if ($ok -eq '1') { return $exe }
        } catch { }
    }
    return $null
}
$Py = Find-Python
if (-not $Py) {
    if (Get-Command winget -ErrorAction SilentlyContinue) {
        Write-Host '   Python not found. Installing Python 3.12 for this user (a few minutes)...'
        winget install --id Python.Python.3.12 -e --scope user --silent --accept-package-agreements --accept-source-agreements
        $Py = Find-Python
    }
    if (-not $Py) {
        Fail ("Python 3.10+ not found and could not be installed automatically.`n" +
              "         Install Python 3.12 from https://www.python.org/downloads/ (tick 'Add python.exe to PATH'),`n" +
              "         then run this script again.")
    }
}
Ok $Py

# --- 3. Copy the connector ------------------------------------------------------
Step "3/6  Copying the connector to $Conn"
New-Item -ItemType Directory -Path $Conn -Force | Out-Null
foreach ($f in 'metis_server.py', 'data_dictionary.md', 'requirements.txt', 'test_metis_server.py') {
    Copy-Item (Join-Path $Kit "connector\$f") $Conn -Force
}
Ok 'Connector files copied'

# --- 4. Python environment ------------------------------------------------------
Step '4/6  Creating the Python environment and installing packages'
if (-not (Test-Path $VenvPy)) {
    & $Py -m venv $Venv
    if ($LASTEXITCODE -ne 0) { Fail 'Could not create the Python environment.' }
}
& $VenvPy -m pip install --quiet --disable-pip-version-check -r (Join-Path $Conn 'requirements.txt')
if ($LASTEXITCODE -ne 0) { Fail 'Package install failed. Check the internet connection and run again.' }
& $VenvPy -m pytest (Join-Path $Conn 'test_metis_server.py') -q -p no:cacheprovider
if ($LASTEXITCODE -ne 0) { Fail 'The connector tests failed. Send a screenshot to the Metis administrator.' }
Ok 'Packages installed and tests passed'

# --- 5. Database login test -----------------------------------------------------
Step '5/6  Testing the read-only database login'
$secure = Read-Host 'ai_reader password (nothing shows as you type)' -AsSecureString
$bstr   = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($secure)
$env:METIS_SQL_PASSWORD   = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($bstr)
[Runtime.InteropServices.Marshal]::ZeroFreeBSTR($bstr)
$env:METIS_SQL_SERVER     = $Server
$env:METIS_SQL_DATABASE   = $Database
$env:METIS_SQL_USER       = 'ai_reader'
$env:METIS_SQL_DRIVER     = $Driver
$env:METIS_SQL_TRUST_CERT = 'no'
$env:METIS_QUERY_LOG      = Join-Path $env:TEMP 'metis_setup_test_log.csv'

$test = @"
import sys
sys.path.insert(0, r'$Conn')
import metis_server as s
try:
    views = s.list_views()['views']
except Exception as e:
    msg = str(e)
    print('ERROR:', msg[:300])
    if '18456' in msg:
        print('HINT: Login failed - the password is wrong.')
    elif '40615' in msg or 'not allowed to access the server' in msg:
        print('HINT: This PC is blocked by the Azure SQL firewall. Add its IP address in the Azure portal (your server > Networking).')
    sys.exit(1)
print('Views found:', ', '.join(v['view_name'] for v in views))
sys.exit(0 if views else 1)
"@
$testFile = Join-Path $env:TEMP 'metis_setup_test.py'
Set-Content -Path $testFile -Value $test -Encoding ASCII
& $VenvPy $testFile
$testExit = $LASTEXITCODE
Remove-Item $testFile -ErrorAction SilentlyContinue
if ($testExit -ne 0) {
    Remove-Item Env:METIS_SQL_PASSWORD -ErrorAction SilentlyContinue
    Fail 'Database test failed (see the message above). Nothing was added to Claude yet.'
}
Ok 'Connected to FinanceDW as ai_reader'

# --- 6. Claude Desktop config ---------------------------------------------------
Step '6/6  Adding Metis to Claude Desktop'
$ConfigDir = Join-Path $env:APPDATA 'Claude'
if (-not (Test-Path $ConfigDir)) {
    $store = Get-ChildItem "$env:LOCALAPPDATA\Packages\Claude_*\LocalCache\Roaming\Claude" -Directory -ErrorAction SilentlyContinue |
             Select-Object -First 1
    if ($store) { $ConfigDir = $store.FullName }
    else {
        Remove-Item Env:METIS_SQL_PASSWORD -ErrorAction SilentlyContinue
        Fail 'Claude Desktop settings folder not found. Install Claude Desktop, open it once and sign in, quit it, then run this script again.'
    }
}
$Config = Join-Path $ConfigDir 'claude_desktop_config.json'
& $VenvPy (Join-Path $Kit 'setup\merge_claude_config.py') $Config $VenvPy (Join-Path $Conn 'metis_server.py')
$mergeExit = $LASTEXITCODE
Remove-Item Env:METIS_SQL_PASSWORD -ErrorAction SilentlyContinue
if ($mergeExit -ne 0) { Fail 'Could not update the Claude config (see the message above).' }
Ok "Config updated: $Config"

Write-Host "`nSetup complete." -ForegroundColor Green
Write-Host 'Open Claude Desktop, start a new chat, and ask: "What views do you have access to?"'
Write-Host 'Click Allow when Claude asks to use the metis-data tools.'
