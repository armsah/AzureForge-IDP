# Developer Guide

AzureForge provisions approved Azure infrastructure from a YAML service specification. The CLI handles local validation and Terraform variable generation; privileged infrastructure execution runs through GitHub Actions.

## Prerequisites

Local development requires the .NET 10 SDK, Terraform, Git and PowerShell. Azure-connected operations additionally require access to the relevant Azure subscription and configured GitHub workflows.

Clone the repository:

```powershell
git clone https://github.com/armsah/AzureForge-IDP.git
Set-Location AzureForge-IDP
```

## Service specification

The reference contract is [`examples/pricing-api.yaml`](../examples/pricing-api.yaml). It describes a .NET 10 service hosted on Container Apps, with scaling limits, workload identity, monitoring, budget and lifecycle requirements.

Optional PostgreSQL, Service Bus and shared AKS namespace capabilities can be enabled through the same contract.

## Validate and generate

Validate the service specification:

```powershell
dotnet run --project ./src/AzureForge.Cli -- validate ./examples/pricing-api.yaml
```

Successful validation reports:

```text
Valid AzureForge service specification: pricing-api
```

Generate Terraform variables:

```powershell
dotnet run --project ./src/AzureForge.Cli -- generate `
  ./examples/pricing-api.yaml `
  --output ./provisioning/services/pricing-api/dev.tfvars.json
```

Inspect the generated configuration:

```powershell
Get-Content ./provisioning/services/pricing-api/dev.tfvars.json
```

Generation is deterministic for the same valid specification and platform version. Developers select supported capabilities rather than supplying arbitrary Terraform.

## Provisioning

The provisioning-request workflow is defined in `.github/workflows/p5-provisioning-pr.yml`. It validates the specification, generates desired state and creates or updates a GitHub pull request.

This workflow does not access Azure or execute Terraform. Separate privileged workflows use Microsoft Entra workload identity federation and remote Terraform state.

Infrastructure changes should be reviewed before applying them. Actual review enforcement depends on repository and environment protection settings.

## Local validation

Build and test the CLI:

```powershell
dotnet build AzureForge.slnx
dotnet test AzureForge.slnx --no-build
```

Run the Terraform test script:

```powershell
./scripts/test-terraform.ps1
```

Validate development environment composition without accessing remote state:

```powershell
terraform -chdir=infra/environments/dev init -backend=false
terraform -chdir=infra/environments/dev validate
terraform -chdir=infra/environments/dev test
```

Test the optional AKS namespace module independently:

```powershell
terraform -chdir=infra/modules/aks-namespace init -backend=false
terraform -chdir=infra/modules/aks-namespace validate
terraform -chdir=infra/modules/aks-namespace test
```

Previously recorded validation results include 11 passing CLI tests, 14 passing development composition tests and two passing AKS namespace tests. These results are historical; they are not produced by running the commands above in this review.

## Operating the platform

The development environment uses Azure Blob Storage for Terraform state. Scheduled GitHub Actions workflows detect infrastructure drift using `terraform plan -detailed-exitcode` and report changes without automatically applying corrections.

Standard monitoring includes Application Insights, Log Analytics, a workbook and alerts for HTTP failures and container restarts. Azure Policy enforces approved regions and resource ownership tags.

Azure budgets are monitoring controls, not spending limits. Service TTL values are validated but do not automatically delete environments.

The default example leaves PostgreSQL, Service Bus and AKS namespace provisioning disabled to limit development costs.

[Golden path](golden-path.md) · [Guardrails](guardrails.md) · [Architecture](architecture/overview.md)
