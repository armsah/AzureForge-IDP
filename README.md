# AzureForge

AzureForge is an Internal Developer Platform (IDP) built with Azure, .NET 10, Terraform, GitHub Actions and Microsoft Entra ID.

The platform transforms declarative service specifications into reviewed and governed Azure infrastructure, demonstrating developer self-service, infrastructure automation, federated authentication and operational governance.

## 1. What problem is solved?

Application teams need consistent infrastructure provisioning without independently implementing security, monitoring, governance and deployment automation.

AzureForge provides a standardized golden path where developers describe service requirements through YAML specifications. The platform validates these requirements, generates deterministic Terraform variables and routes infrastructure changes through GitHub pull requests.

Developers request infrastructure capabilities without writing Terraform resources directly or requiring privileged Azure credentials.

[Product brief](docs/product-brief.md) · [Golden path](docs/golden-path.md)

---

## 2. What is the architecture?

```mermaid
flowchart LR
    DEV[Developer] --> SPEC[YAML Specification]
    SPEC --> CLI[.NET CLI]
    CLI --> VARS[Terraform Variables]
    VARS --> PR[GitHub Pull Request]
    PR --> REVIEW[Human Review]
    REVIEW --> GHA[GitHub Actions]
    GHA --> OIDC[Entra ID / OIDC]
    OIDC --> TF[Terraform]
    TF <--> STATE[Azure Blob State]
    TF --> AZ[Azure]
    AZ --> CA[Container Apps]
    AZ --> PAAS[PostgreSQL / Service Bus]
    AZ --> OBS[Azure Monitor]
    AZ --> GOV[Azure Policy]
    AZ --> COST[Cost Management]
```

| Component                  | Responsibility                                        |
| -------------------------- | ----------------------------------------------------- |
| .NET CLI                   | Specification validation and desired-state generation |
| GitHub Actions             | Provisioning and drift detection                      |
| Microsoft Entra ID         | Federated authentication                              |
| Terraform and Blob Storage | Infrastructure composition and remote state           |
| Azure Container Apps       | Application hosting                                   |
| PostgreSQL and Service Bus | Optional data and messaging capabilities              |
| Azure Monitor              | Operational observability                             |
| Azure Policy               | Governance enforcement                                |
| Azure Cost Management      | Budget monitoring                                     |

Container Apps provides managed hosting and scale-to-zero without requiring Kubernetes cluster management. PostgreSQL and Service Bus are composed according to service requirements.

[Architecture overview](docs/architecture/overview.md) · [Architecture decision](docs/decisions/0001-pr-driven-provisioning.md)

---

## 3. What senior engineering problems are solved?

### Developer self-service

Strongly typed YAML validation and deterministic Terraform variable generation provide a consistent developer interface. Reusable Terraform modules separate service requirements from infrastructure implementation.

### Security and governance

Developer-facing operations are separated from privileged Terraform execution. GitHub Actions uses OIDC federation instead of long-lived Azure client secrets.

Workloads use managed identities, PostgreSQL passwords are excluded from reviewed variable files, and Service Bus local authentication is disabled.

Azure Policy enforces approved deployment regions and required resource tags independently of CLI validation.

[Platform guardrails](docs/guardrails.md)

### Drift detection and observability

Scheduled Terraform plans detect infrastructure drift without automatically applying remediation.

Log Analytics, Application Insights, Azure Monitor workbooks and standardized alerts provide operational visibility. Alerts cover HTTP 5xx responses and container restarts while accommodating scale-to-zero.

[Observability workbook](docs/evidence/p8-observability-workbook.png)

### Cost governance and resource ownership

Monthly budgets and TTL requirements establish cost visibility and lifecycle expectations without enforcing automatic resource destruction.

The platform also supports governed Kubernetes namespaces, resource quotas and limit ranges on externally managed AKS clusters without owning the cluster lifecycle.

---

## 4. How can I run or inspect the demo?

### Prerequisites

- .NET 10 SDK
- Terraform
- PowerShell and Git
- Azure CLI for cloud demonstrations

### .NET build and tests

```powershell
dotnet build AzureForge.slnx
dotnet test AzureForge.slnx --no-build
```

### Service validation and desired-state generation

```powershell
dotnet run --project ./src/AzureForge.Cli -- validate ./examples/pricing-api.yaml

dotnet run --project ./src/AzureForge.Cli -- generate `
  ./examples/pricing-api.yaml `
  --output ./provisioning/services/pricing-api/dev.tfvars.json
```

### Terraform validation

```powershell
./scripts/test-terraform.ps1

Push-Location infra/environments/dev
terraform init -backend=false
terraform validate
terraform test
Pop-Location
```

### Recorded validation results

| Validation                              | Result                                  |
| --------------------------------------- | --------------------------------------- |
| AzureForge CLI tests                    | 11 passed                               |
| Development Terraform composition tests | 14 passed                               |
| AKS namespace module tests              | 2 passed                                |
| Governance module tests                 | 5 passed                                |
| Container Apps                          | Provisioning succeeded                  |
| PostgreSQL 16                           | Ready, public network access disabled   |
| Service Bus                             | Active, local authentication disabled   |
| Azure Policy                            | Non-compliant deployments rejected      |
| Drift detection                         | Drift detected and restoration verified |

Controlled drift detection was validated through GitHub Actions runs `33691290273`, `33691582923` and `33692061685`.

These results demonstrate functional infrastructure validation rather than application performance benchmarks.

Azure demonstrations should use temporary infrastructure. Provisioning and cleanup must respect shared infrastructure ownership boundaries.

[Developer guide](docs/developer-guide.md) · [Portfolio demo](docs/portfolio-demo.md)

---

## 5. Current limitations and next milestones

The platform primarily targets a single development environment using .NET and Azure Container Apps.

PostgreSQL private application connectivity, Service Bus private networking and workload-specific RBAC require further development.

Azure budgets are not hard spending limits. Drift remediation and TTL-based destruction are not automated. AKS namespace capabilities have been tested without provisioning an additional cluster.

Further development includes:

- Multi-environment provisioning and infrastructure promotion.
- Least-privilege RBAC and end-to-end private connectivity.
- Expanded service catalogs and platform APIs.
- Production SLOs and team-specific alert routing.
- Governed infrastructure lifecycle automation.

The project demonstrates platform engineering, infrastructure automation and operational governance rather than a production-certified enterprise platform.

## License

See [LICENSE](LICENSE).
