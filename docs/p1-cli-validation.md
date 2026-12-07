# CLI Service Specification Validation

The AzureForge CLI validates YAML service specifications before generating Terraform variables or provisioning infrastructure.

## Usage

```powershell
dotnet run --project src/AzureForge.Cli -- validate examples/pricing-api.yaml
```

The validator separates YAML parsing from domain validation. Specifications must deserialize into the typed service model and satisfy the supported platform constraints.

## Validation rules

| Field                | Requirement                   |
| -------------------- | ----------------------------- |
| Service name         | Lowercase DNS-compatible name |
| Owner                | Required                      |
| Criticality          | `low`, `medium` or `high`     |
| Runtime              | `dotnet`, version `10`        |
| Compute              | `container-apps`              |
| Minimum replicas     | At least 0                    |
| Maximum replicas     | Between 1 and 10              |
| Scaling              | Minimum cannot exceed maximum |
| Service Bus queues   | Non-empty, unique names       |
| Workload identity    | Required                      |
| Application Insights | Required                      |
| Alert profile        | `standard`                    |
| Monthly budget       | Greater than zero             |

These rules describe the original validation baseline rather than general Azure limitations.

## Exit codes

| Code | Meaning                               |
| ---- | ------------------------------------- |
| 0    | Valid specification                   |
| 2    | Invalid CLI arguments                 |
| 3    | File not found                        |
| 4    | Invalid YAML or service specification |

Automated tests cover valid specifications, malformed YAML and unsupported platform configurations.

Validation does not require Azure credentials or execute Terraform.
