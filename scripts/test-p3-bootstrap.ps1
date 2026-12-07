$ErrorActionPreference = "Stop"

function Invoke-Checked {
    param(
        [Parameter(Mandatory = $true)][string]$Command,
        [Parameter(Mandatory = $true)][string[]]$Arguments
    )

    & $Command @Arguments

    if ($LASTEXITCODE -ne 0) {
        throw "$Command failed with exit code $LASTEXITCODE"
    }
}

Write-Host "Checking bootstrap Terraform formatting..."
Invoke-Checked terraform @("fmt", "-check", "-recursive", "infra/bootstrap")

$roots = @(
    "infra/bootstrap/platform",
    "infra/bootstrap/remote-state-smoke"
)

foreach ($root in $roots) {
    Write-Host ""
    Write-Host "==> $root"

    Push-Location $root

    try {
        Invoke-Checked terraform @("init", "-backend=false", "-input=false")
        Invoke-Checked terraform @("validate")
    }
    finally {
        Pop-Location
    }
}

Write-Host ""
Write-Host "Bootstrap Terraform validation passed."
