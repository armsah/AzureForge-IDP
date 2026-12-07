# AzureForge Portfolio Demo

This walkthrough demonstrates the platform architecture, developer experience and infrastructure governance in approximately 5–10 minutes.

## Developer contract

Open `examples/pricing-api.yaml`.

The specification describes a .NET service with Container Apps hosting, bounded scaling, workload identity, monitoring, budget and lifecycle requirements.

Validate the specification:

```powershell
dotnet run --project src/AzureForge.Cli -- validate examples/pricing-api.yaml
```

Demonstrate rejection of unsupported configuration:

```powershell
dotnet run --project src/AzureForge.Cli -- validate tests/AzureForge.Cli.Tests/Fixtures/invalid-policy.yaml
```

Generate deterministic Terraform variables:

```powershell
dotnet run --project src/AzureForge.Cli -- generate `
  examples/pricing-api.yaml `
  --output provisioning/services/pricing-api/dev.tfvars.json
```

Inspect the generated artifact and explain how AzureForge derives resource names, tags and infrastructure configuration from service intent.

## Infrastructure and security

Open `infra/environments/dev/main.tf` and explain how reusable Terraform modules compose the requested capabilities.

| Workflow                         | Demonstration                                |
| -------------------------------- | -------------------------------------------- |
| `p5-provisioning-pr.yml`         | Desired-state generation and review boundary |
| `p3-oidc-smoke.yml`              | Federated Azure authentication               |
| `p6-provision-container-app.yml` | Privileged infrastructure provisioning       |
| `p7-provision-paas.yml`          | Optional PostgreSQL and Service Bus          |
| `p8-provision-observability.yml` | Standard monitoring and alerts               |
| `p9-provision-governance.yml`    | Azure Policy enforcement                     |
| `p10-drift-detection.yml`        | Infrastructure drift detection               |

The request-generation workflow does not authenticate to Azure. Privileged workflows use short-lived federated credentials and remote Terraform state.

## Operational controls

Show the [Azure Monitor workbook](evidence/p8-observability-workbook.png), HTTP 5xx alerts and container restart monitoring.

Explain how Azure Policy enforces approved regions, mandatory tags and the `managed-by=azureforge` ownership marker.

Scheduled Terraform plans distinguish clean infrastructure, detected drift and execution failures. Drift is reported without automatic remediation.

The service specification also defines a monthly budget and TTL. Budgets do not enforce spending limits, and TTL expiration does not automatically destroy resources.

## Shared infrastructure

The optional AKS namespace module manages namespaces, resource quotas, limit ranges and ownership labels on externally managed clusters.

This capability was validated through mocked Terraform tests. No additional AKS cluster was provisioned for the demonstration.

## Recorded test results

| Test suite                          | Result    |
| ----------------------------------- | --------- |
| .NET CLI                            | 11 passed |
| Development environment composition | 14 passed |
| AKS namespace module                | 2 passed  |

The composition tests cover PostgreSQL and Service Bus independently, together and with both disabled.

See the [developer guide](developer-guide.md) for local validation commands.

## Summary

AzureForge demonstrates how a declarative developer contract, deterministic infrastructure generation and federated provisioning can reduce application-team infrastructure work while maintaining centralized governance and operational visibility.
