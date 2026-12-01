# Project #9 - Checkov setup (Windows PowerShell)
# Explicitly run Checkov with the virtual environment's Python interpreter.
$ErrorActionPreference = 'Stop'

$projectRoot = Split-Path -Parent $PSScriptRoot
$venvPath = Join-Path $projectRoot '.venv'
$python = Join-Path $venvPath 'Scripts\python.exe'
$checkovScript = Join-Path $venvPath 'Scripts\checkov'
$requirements = Join-Path $projectRoot 'requirements.txt'

Write-Host "Project root: $projectRoot"

if (-not (Get-Command py -ErrorAction SilentlyContinue)) {
    throw 'Python launcher (py) not found. Install Python 3.12, then run: py -3.12 --version'
}
if (-not (Test-Path $requirements)) {
    throw "requirements.txt not found at: $requirements"
}

& py -3.12 -m venv $venvPath
if ($LASTEXITCODE -ne 0 -or -not (Test-Path $python)) {
    throw 'Could not create the Python 3.12 virtual environment.'
}

& $python -m pip install --upgrade pip
if ($LASTEXITCODE -ne 0) { throw 'pip upgrade failed.' }

& $python -m pip install -r $requirements
if ($LASTEXITCODE -ne 0) { throw 'Checkov installation failed. Review the pip output above.' }

if (-not (Test-Path $checkovScript)) {
    Write-Host 'Checkov package status:'
    & $python -m pip show checkov
    throw "Checkov Python entry script not found: $checkovScript"
}

# The packaged checkov.cmd can select the wrong Python from PATH on Windows.
# Using the venv Python directly avoids that interpreter mismatch.
& $python $checkovScript --version
if ($LASTEXITCODE -ne 0) { throw 'Checkov version test failed. Check whether the venv Python can import checkov.' }
Write-Host 'Setup complete. You can run .\scripts\scan.ps1 from the project root.' -ForegroundColor Green
