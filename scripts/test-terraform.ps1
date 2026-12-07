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

$terraformRoots = @(
    "infra/modules/resource-group",
    "infra/modules/identity",
    "infra/modules/monitoring",
    "infra/modules/container-app",
    "infra/modules/service-bus",
    "infra/modules/postgres",
    "infra/modules/observability",
    "infra/modules/governance",
    "infra/modules/cost-control",
    "infra/modules/aks-namespace",
    "infra/examples/foundation",
    "infra/environments/dev"
)

Write-Host "Checking Terraform formatting..."
Invoke-Checked terraform @("fmt", "-check", "-recursive", "infra")

foreach ($root in $terraformRoots) {
    Write-Host ""
    Write-Host "==> $root"

    Push-Location $root

    try {
        $initArguments = @(
            "init",
            "-backend=false",
            "-input=false"
        )

        if (Test-Path ".terraform.lock.hcl") {
            $initArguments += "-lockfile=readonly"
        }

        Invoke-Checked terraform $initArguments
        Invoke-Checked terraform @("validate")

        if (Test-Path "tests" -PathType Container) {
            Invoke-Checked terraform @("test")
        }
    }
    finally {
        Pop-Location
    }
}

Write-Host ""
Write-Host "Terraform validation and tests passed."
