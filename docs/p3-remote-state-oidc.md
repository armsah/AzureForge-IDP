# Remote Terraform State and GitHub OIDC

AzureForge uses Azure Blob Storage for remote Terraform state and Microsoft Entra workload identity federation for GitHub Actions authentication.

## Bootstrap infrastructure

The bootstrap configuration in `infra/bootstrap/platform` creates a dedicated resource group, storage account, private blob container and user-assigned managed identity.

Blob versioning and seven-day delete retention protect Terraform state against accidental modification or deletion.

The federated identity credential trusts the `main` branch of `armsah/AzureForge-IDP`. The bootstrap identity receives `Storage Blob Data Contributor` at container scope.

Additional infrastructure deployment permissions are assigned separately.

## Bootstrap procedure

Terraform 1.7 or later, Azure CLI authentication and sufficient Azure permissions are required.

Validate the bootstrap configuration:

```powershell
./scripts/test-p3-bootstrap.ps1
```

Provision the bootstrap resources:

```powershell
Set-Location infra/bootstrap/platform
Copy-Item terraform.tfvars.example terraform.tfvars
```

Configure `terraform.tfvars` before continuing.

```powershell
terraform init
terraform plan
terraform apply
terraform output
```

The bootstrap root initially uses local state because the remote backend does not yet exist. Retain the bootstrap state securely and never commit it to Git.

## GitHub configuration

Configure the following GitHub Actions repository variables using the Terraform outputs and Azure subscription information:

- `AZURE_CLIENT_ID`
- `AZURE_TENANT_ID`
- `AZURE_SUBSCRIPTION_ID`
- `TF_STATE_STORAGE_ACCOUNT`

These identify Azure resources rather than storing authentication secrets.

Run the `P3 OIDC smoke test` workflow to verify Azure authentication and remote backend initialization.

The `infra/bootstrap/remote-state-smoke` configuration exists specifically to validate backend access.

GitHub authentication does not require a stored Azure client secret, storage account key or SAS token.
