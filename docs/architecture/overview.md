# Architecture Overview

AzureForge separates developer requests from privileged infrastructure execution. Application teams describe service requirements in YAML, while the platform validates those requirements, generates Terraform input and manages infrastructure through reviewed GitHub workflows.

## Platform architecture

```mermaid
flowchart TD
    A[Service Specification] --> B[AzureForge CLI]
    B --> C[Validated Terraform Variables]
    C --> D[GitHub Pull Request]
    D --> E[Review and Merge]
    E --> F[GitHub Actions]
    F --> G[Microsoft Entra ID / OIDC]
    G --> H[Terraform]
    H <--> I[Azure Blob State]
    H --> J[Azure Infrastructure]
```

The .NET CLI parses service specifications into strongly typed models, validates supported platform requirements and produces deterministic `.tfvars.json` files. It does not need Azure subscription permissions.

GitHub provides a review boundary between generated desired state and privileged provisioning. The pull-request generation workflow does not authenticate to Azure or run Terraform. Provisioning workflows use Microsoft Entra workload identity federation to obtain short-lived Azure credentials.

Terraform composes approved resources through reusable modules in `infra/modules`, with development environment configuration in `infra/environments/dev`. Remote state is maintained in Azure Blob Storage. Local validation can run without connecting to that backend.

## Infrastructure capabilities

Azure Container Apps is the primary hosting platform, with configurable scaling, ingress and workload identity. PostgreSQL Flexible Server and Service Bus are optional dependencies selected through the service specification.

The platform also provisions standard monitoring through Log Analytics, Application Insights, Azure Monitor workbooks and alerts. Azure Policy enforces approved regions and resource ownership requirements, while Azure Cost Management provides budget monitoring.

An optional Kubernetes module manages namespaces, resource quotas and limit ranges on externally managed AKS clusters. AzureForge does not provision or own the cluster.

## Operational boundaries

Scheduled Terraform plans detect configuration drift and report unexpected infrastructure changes without automatically correcting them.

Budget and TTL settings are included in generated desired state. Budgets provide cost visibility rather than hard spending limits, and TTL expiration does not currently trigger resource destruction.

The implementation focuses on a development environment for .NET services. Production deployment boundaries, private connectivity and automated lifecycle management remain areas for further development.

[Developer guide](../developer-guide.md) · [Platform guardrails](../guardrails.md) · [Provisioning decision](../decisions/0001-pr-driven-provisioning.md)
