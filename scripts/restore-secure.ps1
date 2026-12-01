$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path -Parent $PSScriptRoot
Push-Location $projectRoot
try {
    Copy-Item 'examples/secure/main.tf' 'terraform/main.tf' -Force
    Write-Host 'Secure Terraform restored to terraform/main.tf.' -ForegroundColor Green
    Write-Host 'Next: .\scripts\scan.ps1 (expect PASS), then commit and push.'
}
finally { Pop-Location }
