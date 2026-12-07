# Terraform Variable Generation

AzureForge converts validated YAML service specifications into deterministic Terraform variable files.

## Usage

```powershell
dotnet run --project src/AzureForge.Cli -- generate `
  examples/pricing-api.yaml `
  --output provisioning/services/pricing-api/dev.tfvars.json
```

The generator derives infrastructure configuration from the service contract rather than producing arbitrary Terraform resources.

## Naming and metadata

The development environment defaults to `westeurope`.

For `pricing-api`, generated resource names include:

| Resource             | Name                      |
| -------------------- | ------------------------- |
| Resource group       | `rg-pricing-api-dev-weu`  |
| Managed identity     | `id-pricing-api-dev`      |
| Log Analytics        | `log-pricing-api-dev-weu` |
| Application Insights | `appi-pricing-api-dev`    |

Generated tags include `criticality`, `environment`, `managed-by`, `service` and `team`. The `managed-by` value is fixed to `azureforge`.

## Deterministic serialization

Service Bus queue names use ordinal sorting, tags are stored in a sorted dictionary, and JSON properties use snake_case.

The typed desired-state model provides stable serialization. Repeated generation from the same valid specification and platform version produces byte-identical output.

## Validation and evidence

The generator reuses service specification validation. Invalid specifications return the `InvalidSpec` exit code without writing Terraform variables.

Golden-file tests compare generated output against:

`tests/AzureForge.Cli.Tests/Fixtures/Golden/pricing-api.tfvars.json`

A separate test verifies deterministic Service Bus queue ordering. Manual SHA-256 verification confirmed identical hashes across consecutive generations.

The original generator validation recorded nine passing .NET tests. This is historical evidence from the initial implementation.

The generator does not authenticate to Azure, execute Terraform or create pull requests.
