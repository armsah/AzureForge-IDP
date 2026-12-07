# AzureForge Guardrails

AzureForge restricts service configuration to approved infrastructure patterns. Validation provides early feedback, while Terraform and Azure Policy enforce supported infrastructure boundaries.

## Required controls

Supported workloads use managed identity, and GitHub Actions authenticates to Azure through Microsoft Entra workload identity federation rather than stored client secrets.

Resources must use platform naming conventions and include the following tags where supported:

| Tag           | Requirement                           |
| ------------- | ------------------------------------- |
| `service`     | Identifies the application service    |
| `team`        | Identifies the owning team            |
| `environment` | Identifies the deployment environment |
| `managed-by`  | Must equal `azureforge`               |
| `criticality` | Identifies service criticality        |

Privileged infrastructure changes are intended to pass through GitHub review. Enforced approvals and deployment restrictions require the corresponding GitHub repository and environment protection settings.

Managed environments use approved remote Terraform state rather than locally maintained state.

## Supported configuration

The primary runtime is .NET, with Azure Container Apps as the standard compute target. PostgreSQL and Service Bus are approved optional dependencies; Kubernetes namespace provisioning is available only against an externally managed AKS cluster.

Deployments are restricted to `westeurope` and `northeurope`.

The baseline service configuration uses:

```yaml
compute:
  minReplicas: 0
  maxReplicas: 5

security:
  publicIngress: false
  workloadIdentity: true

observability:
  appInsights: true
  alerts: standard
```

Public ingress requires an explicit request and remains subject to platform policy. Application teams cannot provide arbitrary Azure regions, resource SKUs, subscription-wide permissions or raw Terraform through the service specification.

## Enforcement

The CLI validates the service contract before Terraform variable generation. Terraform modules apply standardized configuration, while Azure Policy provides authoritative enforcement for selected Azure resource constraints.

Live negative tests demonstrated rejection of resources deployed to an unapproved region, resources missing the `criticality` tag and resources using an invalid `managed-by` value.

Cost budgets provide monitoring rather than spending limits. Environment TTL is validated but does not automatically destroy resources. Drift detection reports unexpected changes without applying remediation.

These controls define the current development golden path. Production adoption would require stricter deployment permissions, review enforcement and additional networking controls.

[Architecture](architecture/overview.md) · [Golden path](golden-path.md)
