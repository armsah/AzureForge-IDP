# AzureForge

AzureForge is an opinionated **Internal Developer Platform (IDP)** that turns a small YAML service contract into reviewed, governed Azure infrastructure.

Developers describe service intent; AzureForge validates it, generates deterministic Terraform desired state, routes changes through a GitHub pull request, and executes privileged Terraform through GitHub Actions using Microsoft Entra workload identity federation.

## 1. Problem and Business Scenario

Application teams should not need to independently design Terraform structure, Azure naming, identity, monitoring, governance, CI/CD authentication, drift detection, and cost controls for every service.

AzureForge moves these concerns into a reusable platform golden path.

A developer requests capabilities through YAML:

```yaml
service:
  name: pricing-api
  owner: commerce-team

runtime:
  language: dotnet
  version: "10"

compute:
  type: container-apps
  minReplicas: 0
  maxReplicas: 5

data:
  postgres: false

messaging:
  serviceBus:
    queues: []

security:
  publicIngress: false
  workloadIdentity: true

observability:
  appInsights: true
  alerts: standard

cost:
  monthlyBudgetEur: 80

lifecycle:
  ttlDays: 30
```

AzureForge converts this intent into governed infrastructure without requiring developers to write Terraform resources directly.

## 2. 30-Second Architecture Diagram

```mermaid
flowchart LR
    DEV["Developer"] --> SPEC["YAML Service Spec"]
    SPEC --> CLI["AzureForge CLI"]
    CLI --> TFVARS["Deterministic tfvars"]
    TFVARS --> PR["GitHub PR"]
    PR --> REVIEW["Human Review"]
    REVIEW --> GHA["GitHub Actions"]
    GHA --> OIDC["Entra ID / OIDC"]
    OIDC --> TF["Terraform"]
    TF --> AZ["Azure"]

    TF <--> STATE["Azure Blob State"]

    AZ --> CA["Container Apps"]
    AZ --> PAAS["Postgres / Service Bus"]
    AZ --> OBS["Azure Monitor"]
    AZ --> GOV["Azure Policy"]
    AZ --> COST["Cost Controls"]
```

**Primary trust boundary:** developers generate desired state; privileged Azure execution happens only through the reviewed CI/CD path.

## 3. Engineering Highlights

- Strongly typed C#/.NET YAML validation.
- Deterministic service-spec → `.tfvars.json` generation.
- Reusable Terraform modules with mocked provider tests.
- Azure Container Apps golden path.
- Optional PostgreSQL and Service Bus composition.
- Azure Blob remote Terraform state.
- Secretless GitHub → Azure OIDC authentication.
- Pull-request review before privileged execution.
- Azure Policy region/tag enforcement.
- Log Analytics, Application Insights, workbook, and standard alerts.
- Scheduled Terraform drift detection without automatic remediation.
- Per-environment Azure cost budget and bounded TTL.
- Optional governed namespace reuse on externally managed AKS.

## 4. Architecture and Service-Selection Decisions

**Container Apps** is the primary compute platform because it provides a managed container abstraction, autoscaling, workload identity, monitoring integration, and scale-to-zero without requiring application teams to operate Kubernetes.

**Terraform** provides declarative infrastructure, reusable modules, remote state, plan-before-apply behavior, testing, and drift detection.

**GitHub pull requests** form the human review boundary between developer intent and privileged infrastructure execution.

**PostgreSQL and Service Bus** are optional capabilities rather than mandatory infrastructure, keeping the golden path composable.

**AKS** is treated as shared infrastructure. AzureForge can own a governed namespace, `ResourceQuota`, and `LimitRange` without owning the cluster lifecycle.

## 5. Security Model

```text
Developer
   ↓
Validated desired state
   ↓
GitHub Pull Request
   ↓
Human Review
   ↓
GitHub Actions
   ↓ OIDC
Microsoft Entra ID
   ↓
Terraform
   ↓
Azure
```

Key controls:

- no long-lived Azure client secret for CI;
- short-lived OIDC credentials;
- user-assigned managed identity for workloads;
- PostgreSQL password excluded from reviewed tfvars;
- Service Bus local authentication disabled;
- Azure Policy `deny` enforcement;
- privileged Terraform execution separated from developer-facing generation.

Approved regions:

```text
westeurope
northeurope
```

Required tags:

```text
service
team
environment
managed-by
criticality
```

with:

```text
managed-by = azureforge
```

## 6. Reliability and Failure Model

AzureForge favors **visible failure over silent remediation**.

- Invalid YAML/policy → rejected by CLI.
- Invalid infrastructure configuration → rejected by Terraform.
- Unapproved infrastructure → rejected by Azure Policy.
- Failed Terraform plan → deployment stops.
- Infrastructure drift → scheduled workflow fails visibly and retains evidence.
- Drift is **not automatically remediated**.
- TTL is validated but does **not silently destroy** environments.

A controlled drift test produced:

```text
Plan: 0 to add, 1 to change, 0 to destroy
```

After restoration:

```text
No changes. Your infrastructure matches the configuration.
```

## 7. Observability and SLOs

The golden path provisions:

- Log Analytics;
- Application Insights;
- Azure Monitor workbook;
- HTTP 5xx alert;
- Container restart alert.

| Alert    | Condition         | Window |
| -------- | ----------------- | ------ |
| HTTP 5xx | 5xx requests > 0  | 5 min  |
| Restarts | restart count > 2 | 5 min  |

`min_replicas = 0` is valid, so scale-to-zero is not treated as an incident.

The project demonstrates the telemetry foundation for SLOs but does not claim a complete production error-budget/SLO system.

## 8. Deployment and CI/CD

The provisioning flow is:

```text
service.yaml
    ↓
CLI validation
    ↓
deterministic tfvars
    ↓
GitHub PR
    ↓
human review + merge
    ↓
GitHub OIDC
    ↓
Terraform
    ↓
Azure
```

The PR-generation workflow does **not** authenticate to Azure or execute Terraform.

Privileged workflows reuse remote Terraform state and extend the same environment composition.

A separate scheduled workflow runs:

```text
terraform plan -detailed-exitcode
```

daily to detect infrastructure drift.

## 9. How to Run Locally

Build and test:

```powershell
dotnet build
dotnet test
```

Validate the example:

```powershell
dotnet run --project .\src\AzureForge.Cli -- validate .\examples\pricing-api.yaml
```

Generate Terraform desired state:

```powershell
dotnet run --project .\src\AzureForge.Cli -- generate `
  .\examples\pricing-api.yaml `
  --output .\provisioning\services\pricing-api\dev.tfvars.json
```

Run Terraform tests:

```powershell
.\scripts\test-terraform.ps1
```

Or test the development composition directly:

```powershell
terraform -chdir=infra\environments\dev init -backend=false
terraform -chdir=infra\environments\dev validate
terraform -chdir=infra\environments\dev test
```

## 10. How to Deploy a Low-Cost Azure Demo

The canonical demo is `pricing-api` in `westeurope`.

Use:

```yaml
compute:
  minReplicas: 0

data:
  postgres: false

messaging:
  serviceBus:
    queues: []

cost:
  monthlyBudgetEur: 80

lifecycle:
  ttlDays: 30
```

Keeping optional PostgreSQL, Service Bus, and AKS capabilities disabled reduces demo infrastructure.

The budget provides cost visibility; it is **not a hard Azure spending cap**.

Provision through the reviewed GitHub workflow rather than bypassing the PR/OIDC security boundary.

## 11. Test and Benchmark Results

Validated automated-test evidence includes:

```text
AzureForge CLI:                 11 passed, 0 failed
Dev Terraform composition:     14 passed, 0 failed
AKS namespace module:           2 passed, 0 failed
Governance module:              5 passed, 0 failed
```

Live Azure evidence includes:

```text
Container App: provisioningState = Succeeded

PostgreSQL:
  state = Ready
  version = 16
  public network access = Disabled

Service Bus:
  status = Active
  local authentication = Disabled
```

Azure Policy negative tests successfully rejected:

- deployment to `eastus`;
- missing `criticality`;
- `managed-by=manual`.

Controlled drift detection:

```text
Clean run:       33691290273 → success
Drift run:       33691582923 → failure by design
Restored run:    33692061685 → success
```

These are functional validation results. The project does not currently claim application throughput or latency benchmarks.

## 12. Known Trade-offs / Production Improvements

Current deliberate boundaries:

- primarily one `dev` environment;
- .NET is the primary runtime;
- Container Apps is the primary compute platform;
- PostgreSQL private application connectivity is not fully implemented;
- Service Bus private networking/workload RBAC can be extended;
- alert notification destinations are not yet team-driven;
- Azure budgets are monitoring controls, not hard spending caps;
- TTL does not automatically destroy environments;
- AKS namespace capability was tested without provisioning another cluster;
- deployment RBAC should be narrowed further for production.

Future evolution could add multi-environment promotion, richer service catalogs, platform APIs, stronger production approval boundaries, automated TTL cleanup, and platform-level SLOs.

## 13. Demo Walkthrough

A concise interview/demo path:

1. Open `examples/pricing-api.yaml` and explain the developer contract.
2. Run CLI validation.
3. Generate deterministic `.tfvars.json`.
4. Show `infra/environments/dev` and reusable Terraform modules.
5. Explain the GitHub PR human-review boundary.
6. Show GitHub OIDC instead of Azure client secrets.
7. Show the Container Apps deployment.
8. Show optional PostgreSQL/Service Bus composition.
9. Show the Azure Monitor workbook and alerts.
10. Show Azure Policy negative-test evidence.
11. Show the controlled drift-detection result.
12. Show budget/TTL controls and optional shared-AKS namespace reuse.
13. Finish with the automated test results.

The core message:

> AzureForge turns a small developer-facing service contract into deterministic, reviewed, governed, observable Azure infrastructure while keeping privileged execution behind a federated CI/CD trust boundary.

More detailed walkthroughs:

- [Developer Guide](docs/developer-guide.md)
- [Portfolio Demo](docs/portfolio-demo.md)
- [Architecture Overview](docs/architecture/overview.md)
- [Golden Path](docs/golden-path.md)
- [Guardrails](docs/guardrails.md)

## 14. Resource Cleanup

Use Terraform rather than manually deleting individual Azure resources.

Review destruction first:

```powershell
terraform -chdir=infra\environments\dev plan `
  -destroy `
  -var-file=../../../provisioning/services/pricing-api/dev.tfvars.json
```

For infrastructure deployed through GitHub, cleanup should ideally follow the same trusted execution model:

```text
Explicit cleanup
      ↓
Reviewed Terraform destroy
      ↓
GitHub Actions + OIDC
      ↓
Azure
```

Do **not** automatically delete shared platform infrastructure such as:

- Terraform remote-state resources;
- GitHub OIDC bootstrap identity;
- externally managed AKS clusters.

The ownership principle is simple:

> AzureForge cleans up resources it owns without destroying shared infrastructure it only consumes.

---

### Documentation

For deeper implementation details:

- [Developer Guide](docs/developer-guide.md)
- [Portfolio Demo](docs/portfolio-demo.md)
- [Architecture Overview](docs/architecture/overview.md)
- [Golden Path](docs/golden-path.md)
- [Guardrails](docs/guardrails.md)
- [Product Brief](docs/product-brief.md)
