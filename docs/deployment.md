# Deployment guide

## Prerequisites

- Terraform 1.6+
- Azure CLI authenticated to the intended tenant
- Contributor access for resources and appropriate permission for policy assignments
- A separately created, secured Azure Storage backend for shared state

## Review before deployment

1. Copy `terraform.tfvars.example` to an untracked `terraform.tfvars`.
2. Replace all example CIDRs and names.
3. Confirm the Azure region and regional availability.
4. Confirm subscription policy and quota constraints.
5. Keep `enable_allowed_locations_policy = false` until governance impact is approved.
6. Configure remote state outside this repository for team usage.

## Commands

```bash
az login
az account set --subscription "<subscription-name-or-id>"
terraform init
terraform fmt -check -recursive
terraform validate
terraform plan -out main.tfplan
terraform apply main.tfplan
```

Destroying infrastructure is intentionally undocumented as a copy-paste command. Resolve the exact target and state ownership before any destructive operation.

