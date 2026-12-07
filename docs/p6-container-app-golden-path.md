# Container Apps Provisioning

AzureForge provisions Container Apps infrastructure from reviewed Terraform variables through GitHub Actions and Microsoft Entra workload identity federation.

## Infrastructure composition

The development environment is defined in `infra/environments/dev` and uses reusable modules for resource groups, managed identity, monitoring and Container Apps.

The original Container Apps deployment provisions six Azure resources:

| Resource                   | Name                      |
| -------------------------- | ------------------------- |
| Resource group             | `rg-pricing-api-dev-weu`  |
| Managed identity           | `id-pricing-api-dev`      |
| Log Analytics              | `log-pricing-api-dev-weu` |
| Application Insights       | `appi-pricing-api-dev`    |
| Container Apps environment | `cae-pricing-api-dev-weu` |
| Container App              | `pricing-api`             |

The initial workload uses `mcr.microsoft.com/k8se/quickstart:latest` to demonstrate infrastructure provisioning independently of application image delivery.

The reference configuration disables public ingress, requires workload identity and supports scaling between zero and five replicas.

## Provisioning workflow

The privileged workflow is defined in:

`.github/workflows/p6-provision-container-app.yml`

It validates the provisioning artifact, authenticates to Azure, initializes remote state, validates Terraform, creates and applies a saved plan, and verifies the resulting Container App.

The workflow requests:

```yaml
permissions:
  contents: read
  id-token: write
```

The original development deployment uses the remote state key:

`p6-pricing-api-dev.tfstate`

Terraform authentication uses `ARM_USE_OIDC`, `ARM_USE_AZUREAD`, `ARM_CLIENT_ID`, `ARM_TENANT_ID` and `ARM_SUBSCRIPTION_ID`.

## Azure permissions

The portfolio deployment identity has `Storage Blob Data Contributor` at state-container scope and `Contributor` at subscription scope.

The Contributor role permits infrastructure management but does not permit Azure RBAC role assignments.

Production deployment permissions should be restricted to dedicated infrastructure scopes or custom provisioning roles.

The pull-request generation workflow does not receive these Azure permissions.

## Validation evidence

The original Container Apps deployment produced the following Terraform plan:

```text
Plan: 6 to add, 0 to change, 0 to destroy.
```

Terraform validation, GitHub OIDC authentication, remote state initialization and Container Apps provisioning were successfully demonstrated.

This evidence covers the original compute baseline. Optional PaaS, governance, alerting and cost-control capabilities extend that baseline in the current environment composition.
