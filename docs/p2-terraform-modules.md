# Terraform Module Library

AzureForge uses reusable Terraform modules to standardize infrastructure configuration and expose stable interfaces between platform capabilities.

## Foundation modules

| Module           | Responsibility                                         |
| ---------------- | ------------------------------------------------------ |
| `resource-group` | Resource placement, naming and tags                    |
| `identity`       | User-assigned managed identity                         |
| `monitoring`     | Log Analytics and workspace-based Application Insights |

The foundation composition in `infra/examples/foundation` demonstrates how module outputs are consumed by dependent modules.

Resource configuration and applicable guardrails are validated before Azure API execution. The identity module does not introduce client secrets.

## Testing

Terraform native tests use a mocked AzureRM provider to validate module behavior and composition without Azure credentials or live infrastructure.

The foundation composition requires Terraform 1.7 or later and AzureRM versions `>= 5.2.0, < 6.0.0`.

Run the repository test script:

```powershell
./scripts/test-terraform.ps1
```

The foundation modules are reused by the development environment alongside Container Apps and optional infrastructure capabilities.

[Module reference](../infra/modules/README.md)
