output "AZURE_RESOURCE_GROUP" {
  description = "Primary platform resource group used by Azure Developer CLI."
  value       = azurerm_resource_group.platform.name
}

output "hub_vnet_id" {
  description = "Resource ID of the hub virtual network."
  value       = module.network.hub_vnet_id
}

output "spoke_vnet_ids" {
  description = "Resource IDs of all spoke virtual networks."
  value       = module.network.spoke_vnet_ids
}

output "log_analytics_workspace_id" {
  description = "Resource ID of the central Log Analytics workspace."
  value       = module.observability.workspace_id
}

output "key_vault_uri" {
  description = "URI of the platform Key Vault."
  value       = module.security.vault_uri
}

