#Requires -Version 5.1
<#
    Meown installer (Windows)

    - Detects a Python 3.11 interpreter.
    - If none is found (e.g. the user only has Python 3.14), installs Python 3.11
      automatically (winget first, then the official python.org installer, per-user).
    - Creates an isolated virtual environment under %LOCALAPPDATA%\Meown\venv.
    - Installs the latest "meown" wheel from PyPI (all dependencies, prebuilt, no compiler).
    - Adds a "meown" launcher to the user PATH.

    Usage (one line, from any shell):
      powershell -NoProfile -ExecutionPolicy Bypass -Command "irm https://raw.githubusercontent.com/QMML-Labs/Meown/main/install.ps1 | iex"

    Safe to re-run: it reuses an existing venv and upgrades meown.
#>
[CmdletBinding()]
param(
    [string]$VenvPath = (Join-Path $env:LOCALAPPDATA 'Meown\venv'),
    [string]$BinPath  = (Join-Path $env:LOCALAPPDATA 'Meown\bin')
)

$ErrorActionPreference = 'Stop'

function Write-Step([string]$msg) { Write-Host "==> $msg" -ForegroundColor Cyan }
function Fail([string]$msg)      { Write-Host "ERROR: $msg" -ForegroundColor Red; exit 1 }

Write-Host ""
Write-Host "  Meown installer" -ForegroundColor Green
Write-Host "  ----------------" -ForegroundColor DarkGray

# --- 1. Locate a Python 3.11 interpreter -------------------------------------
function Get-Py311Version([string]$exe) {
    try {
        $v = & $exe -c "import sys;print('%d.%d' % sys.version_info[:2])" 2>$null
        if ($LASTEXITCODE -eq 0 -and "$v".Trim() -eq '3.11') { return $true }
    } catch {}
    return $false
}

function Find-Python311 {
    # 1) py launcher (registered interpreters)
    try {
        if ((Get-Command py -ErrorAction SilentlyContinue)) {
            $exe = & py -3.11 -c "import sys;print(sys.executable)" 2>$null
            if ($LASTEXITCODE -eq 0 -and $exe -and (Test-Path $exe)) {
                if (Get-Py311Version $exe.Trim()) { return $exe.Trim() }
            }
        }
    } catch {}

    # 2) python3.11 on PATH
    $c = Get-Command python3.11 -ErrorAction SilentlyContinue
    if ($c -and (Get-Py311Version $c.Source)) { return $c.Source }

    # 3) common per-user install location
    $cand = Join-Path $env:LOCALAPPDATA 'Programs\Python\Python311\python.exe'
    if ((Test-Path $cand) -and (Get-Py311Version $cand)) { return $cand }

    return $null
}

$py311 = Find-Python311

if (-not $py311) {
    Write-Step "Python 3.11 not found. Installing it now (you may see a UAC prompt)..."

    $installed = $false
    $winget = Get-Command winget -ErrorAction SilentlyContinue
    if ($winget) {
        Write-Host "   Trying winget..."
        try {
            winget install -e --id Python.Python.3.11 --accept-package-agreements --accept-source-agreements --disable-interactivity 2>&1 | ForEach-Object { Write-Host "   $_" }
            if ($LASTEXITCODE -eq 0) { $installed = $true }
        } catch { Write-Warning "winget failed: $($_.Exception.Message)" }
    } else {
        Write-Host "   winget not available; will use the python.org installer."
    }

    $py311 = Find-Python311
    if ($py311) { $installed = $true }

    if (-not $installed) {
        Write-Step "Downloading the official Python 3.11 installer (per-user, silent)..."
        $url = 'https://www.python.org/ftp/python/3.11.9/python-3.11.9-amd64.exe'
        $installer = Join-Path $env:TEMP 'meown-python-3.11.9-amd64.exe'
        try {
            Invoke-WebRequest -Uri $url -OutFile $installer -UseBasicParsing
        } catch {
            Fail "Could not download Python 3.11. Check your internet connection and try again."
        }
        Write-Host "   Running installer (InstallAllUsers=0, PrependPath=1, Include_pip=1)..."
        Start-Process -FilePath $installer -ArgumentList @(
            '/quiet','InstallAllUsers=0','PrependPath=1','Include_pip=1','Include_test=0','Include_launcher=1'
        ) -Wait
        $py311 = Find-Python311
        if (-not $py311) {
            $cand = Join-Path $env:LOCALAPPDATA 'Programs\Python\Python311\python.exe'
            if (Test-Path $cand) { $py311 = $cand }
        }
    }

    if (-not $py311) {
        Fail "Could not install or locate Python 3.11. Install it manually from https://www.python.org/downloads/release/python-3119/ then re-run this installer."
    }
}

Write-Step "Using Python 3.11: $py311"

# --- 2. Create / reuse the virtual environment -------------------------------
$venvPy = Join-Path $VenvPath 'Scripts\python.exe'
if (Test-Path $venvPy) {
    Write-Step "Reusing existing environment at $VenvPath"
} else {
    Write-Step "Creating virtual environment at $VenvPath"
    & $py311 -m venv $VenvPath
    if ($LASTEXITCODE -ne 0 -or -not (Test-Path $venvPy)) { Fail "Failed to create the virtual environment." }
}

# --- 3. Upgrade pip ----------------------------------------------------------
Write-Step "Upgrading pip..."
& $venvPy -m pip install --upgrade pip --quiet

# --- 4. Install meown (latest) ----------------------------------------------
Write-Step "Installing meown and all dependencies (first run downloads ~2.5 GB)..."
& $venvPy -m pip install --upgrade meown
if ($LASTEXITCODE -ne 0) { Fail "pip install meown failed. See the messages above." }

# --- 5. Create the meown launcher -------------------------------------------
New-Item -ItemType Directory -Force -Path $BinPath | Out-Null
$meownExe = Join-Path $VenvPath 'Scripts\meown.exe'
if (-not (Test-Path $meownExe)) { Fail "meown launcher was not created by pip." }
$cmdPath = Join-Path $BinPath 'meown.cmd'
@"
@echo off
"$meownExe" %*
"@ | Set-Content -LiteralPath $cmdPath -Encoding ascii

# --- 6. Ensure the launcher directory is on the user PATH --------------------
$userPath = [Environment]::GetEnvironmentVariable('Path','User')
if ($userPath -notlike "*$BinPath*") {
    [Environment]::SetEnvironmentVariable('Path', "$userPath;$BinPath", 'User')
    Write-Step "Added $BinPath to your user PATH."
}
if ($env:Path -notlike "*$BinPath*") { $env:Path = "$env:Path;$BinPath" }

# --- Done --------------------------------------------------------------------
Write-Host ""
Write-Host "  Meown installed successfully." -ForegroundColor Green
Write-Host "  Launch the GUI:  meown" -ForegroundColor Yellow
Write-Host "  Environment:     $VenvPath"
Write-Host "  (If 'meown' is not found, open a NEW terminal so the PATH update applies.)"
Write-Host ""