# AzureForge Golden Path

The AzureForge golden path provides a consistent way to request and provision Azure infrastructure. Developers define service requirements; the platform controls naming, resource configuration, security, monitoring and infrastructure execution.

## Supported workload

The primary workload is a .NET 10 service running on Azure Container Apps. The platform supplies managed identity, standardized monitoring, resource tags, governance and Terraform-based provisioning.

The canonical service specification is [`examples/pricing-api.yaml`](../examples/pricing-api.yaml).

Developers can optionally request PostgreSQL, Service Bus queues or a governed namespace on an externally managed AKS cluster. The reference service keeps these capabilities disabled to reduce development costs.

## Provisioning workflow

```mermaid
flowchart LR
    A[YAML Contract] --> B[CLI Validation]
    B --> C[Terraform Variables]
    C --> D[GitHub Pull Request]
    D --> E[Reviewed Change]
    E --> F[GitHub Actions / OIDC]
    F --> G[Terraform]
    G --> H[Azure]
```

The CLI rejects unsupported specifications before generating infrastructure input. The generated variables are deterministic, making changes easier to review.

The pull-request workflow produces the provisioning artifact without connecting to Azure. Privileged workflows subsequently use Microsoft Entra federation and Terraform remote state.

## Local workflow

Validate the reference specification:

```powershell
dotnet run --project ./src/AzureForge.Cli -- validate ./examples/pricing-api.yaml
```

Generate Terraform variables:

```powershell
dotnet run --project ./src/AzureForge.Cli -- generate `
  ./examples/pricing-api.yaml `
  --output ./provisioning/services/pricing-api/dev.tfvars.json
```

The resulting file is reviewed before privileged provisioning.

## Platform defaults and boundaries

Container Apps uses bounded scaling and supports scale-to-zero. Public ingress is disabled by default, workload identity is required, and standard monitoring is included.

Azure Policy enforces approved deployment regions and resource ownership metadata. Monthly budgets provide cost visibility, while scheduled Terraform plans expose infrastructure drift.

Optional AKS namespace provisioning manages only namespace-level resources. The shared cluster remains externally managed.

The current implementation targets development environments. TTL expiration is not automatically enforced through deletion, and detected drift requires reviewed remediation.

[Developer guide](developer-guide.md) · [Platform guardrails](guardrails.md)
