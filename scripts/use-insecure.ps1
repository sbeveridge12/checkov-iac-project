$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path -Parent $PSScriptRoot
Push-Location $projectRoot
try {
    $branch = (git branch --show-current).Trim()
    if ($LASTEXITCODE -ne 0) { throw 'Git is required for the demo.' }
    if ($branch -eq 'main' -or $branch -eq 'master' -or [string]::IsNullOrWhiteSpace($branch)) {
        throw 'Refusing to modify main/master or a detached HEAD. Create a demo branch first: git switch -c demo/insecure-terraform'
    }
    Copy-Item 'examples/insecure/main.tf' 'terraform/main.tf' -Force
    Write-Host 'Intentionally insecure Terraform copied into terraform/main.tf.' -ForegroundColor Yellow
    Write-Host 'Next: .\scripts\scan.ps1 (expect FAIL), then commit and create a PR.'
}
finally { Pop-Location }
