# Architecture decisions

## Hub-and-spoke topology

The hub isolates shared connectivity from workload spokes. Spokes do not peer directly, keeping routing and inspection decisions centralized. The example creates two spokes so reviewers can see how the module scales across environments.

## Identity and secrets

Key Vault uses Azure RBAC rather than legacy access policies. Purge protection and soft-delete retention are enabled. Public access is configurable because private endpoints require environment-specific DNS and connectivity decisions; production deployments should normally disable public access and add private endpoints.

## Observability

Log Analytics is centralized in the platform resource group. Key Vault audit events are sent to the workspace. Additional resource diagnostics should be added per service and organization retention requirements.

## Governance

The allowed-locations assignment is optional because subscription policy changes can affect unrelated workloads. It is disabled in the example variables and must be explicitly enabled.

## Deliberate omissions

- No credentials, secrets, tenant IDs, subscription IDs, or backend coordinates
- No forced Azure Firewall deployment and associated cost
- No claim that one policy represents a complete governance baseline
- No production deployment executed as part of this portfolio project

