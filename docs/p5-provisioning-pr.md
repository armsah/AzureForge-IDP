# Provisioning Pull Requests

AzureForge separates infrastructure request generation from privileged Terraform execution through GitHub pull requests.

## Workflow

The manually triggered workflow is defined in:

`.github/workflows/p5-provisioning-pr.yml`

It accepts a repository-relative YAML specification under `examples/`, with `examples/pricing-api.yaml` as the default.

The workflow validates the input path, builds and tests the .NET CLI, generates Terraform variables and creates or updates a provisioning pull request.

## Provisioning artifacts

For `pricing-api` in the development environment:

| Artifact           | Value                                               |
| ------------------ | --------------------------------------------------- |
| Desired state      | `provisioning/services/pricing-api/dev.tfvars.json` |
| Branch             | `azureforge/provision/pricing-api-dev`              |
| Pull request title | `provision: pricing-api dev`                        |

Repeated requests for the same service and environment reuse the provisioning branch and update an existing open pull request.

The pull request records the service, environment, source specification and generated artifact.

## Security boundary

The workflow requests repository permissions only:

```yaml
permissions:
  contents: write
  pull-requests: write
```

It does not request an OIDC token, authenticate to Azure or execute Terraform.

The repository must permit GitHub Actions to create pull requests. The workflow does not approve or merge its own requests.

Infrastructure execution is handled separately through privileged workflows consuming reviewed desired state.

## Validation evidence

The provisioning workflow was demonstrated through a manual execution, generated branch, Terraform variable artifact and provisioning pull request.

This establishes the intended review boundary without granting Azure infrastructure permissions to the request-generation workflow.
