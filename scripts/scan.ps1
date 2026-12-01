param(
    [ValidateSet('terraform', 'examples/secure', 'examples/insecure')]
    [string] $Directory = 'terraform'
)

$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path -Parent $PSScriptRoot
$python = Join-Path $projectRoot '.venv\Scripts\python.exe'
$checkovScript = Join-Path $projectRoot '.venv\Scripts\checkov'
if (-not (Test-Path $python) -or -not (Test-Path $checkovScript)) {
    throw 'Checkov virtual environment not set up. Run .\scripts\setup.ps1 first.'
}

Push-Location $projectRoot
try {
    & $python $checkovScript -d $Directory --framework terraform --check 'CKV_AWS_24,CKV_AWS_53,CKV_AWS_54,CKV_AWS_55,CKV_AWS_56' --compact
    $status = $LASTEXITCODE
    if ($status -eq 0) { Write-Host 'TARGETED CHECKOV GATE: PASS' -ForegroundColor Green }
    else { Write-Host 'TARGETED CHECKOV GATE: FAIL' -ForegroundColor Red }
    exit $status
}
finally {
    Pop-Location
}
