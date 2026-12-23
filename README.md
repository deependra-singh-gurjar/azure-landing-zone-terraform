# Azure Landing Zone with Terraform

A compact, production-minded Azure landing-zone reference architecture built as a personal portfolio project. It demonstrates modular Terraform, hub-and-spoke networking, centralized observability, Key Vault hardening, tagging, and optional subscription policy assignment.

> This is an original reference implementation. It contains no customer infrastructure, employer code, credentials, state, or production identifiers. Review cost and policy impact before deploying.

## What this demonstrates

- Reusable Terraform modules and typed inputs
- Hub-and-spoke VNets with bidirectional peering
- Subnet-level NSGs and default-deny inbound posture
- Central Log Analytics and resource diagnostics
- Key Vault with RBAC, purge protection, and optional public-network access
- Optional Azure Policy assignment for allowed locations
- Azure Developer CLI-compatible Terraform layout
- CI checks for formatting, validation, and security scanning

## Architecture

```mermaid
flowchart LR
  Internet((Internet))
  Hub[Hub VNet\nShared services subnet]
  Dev[Development spoke\nApplication + data subnets]
  Prod[Production spoke\nApplication + data subnets]
  KV[Azure Key Vault\nRBAC + purge protection]
  LAW[Log Analytics\nCentral diagnostics]
  Policy[Azure Policy\nAllowed locations]

  Hub <--> Dev
  Hub <--> Prod
  Dev --> KV
  Prod --> KV
  Hub --> LAW
  Dev --> LAW
  Prod --> LAW
  Policy -. governs .-> Hub
  Policy -. governs .-> Dev
  Policy -. governs .-> Prod
  Internet -. controlled access only .-> Hub
```

See [docs/architecture.md](docs/architecture.md) for decisions and trade-offs.

## Repository layout

```text
infra/
  main.tf
  variables.tf
  outputs.tf
  providers.tf
  main.tfvars.json
  terraform.tfvars.example
  modules/
    network/
    observability/
    security/
docs/
  architecture.md
  deployment.md
```

## Validate locally

```bash
cd infra
terraform fmt -check -recursive
terraform init -backend=false
terraform validate
```

## Deploy intentionally

Deployment is deliberately not automatic. Copy the example variables, select your own subscription and region, review every CIDR and policy assignment, then follow [docs/deployment.md](docs/deployment.md). Never commit a populated state or secrets.

## Design limitations

This repository is intentionally smaller than an enterprise-scale landing zone. A real implementation typically adds management groups, identity subscriptions, Azure Firewall, DDoS Network Protection, private DNS, private endpoints, centralized egress, Defender plans, budgets, and organization-specific policy initiatives.

## Author

Deependra Singh Gurjar — Azure Platform and Cloud Automation Engineer

