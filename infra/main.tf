locals {
  prefix = "lz-${var.environment_name}"
  tags = merge(var.tags, {
    "azd-env-name" = var.environment_name
  })
}

resource "azurerm_resource_group" "platform" {
  name     = "rg-${local.prefix}-platform"
  location = var.location
  tags     = local.tags
}

resource "azurerm_resource_group" "network" {
  name     = "rg-${local.prefix}-network"
  location = var.location
  tags     = local.tags
}

module "observability" {
  source = "./modules/observability"

  name                = "log-${local.prefix}"
  location            = var.location
  resource_group_name = azurerm_resource_group.platform.name
  retention_days      = var.log_retention_days
  tags                = local.tags
}

module "network" {
  source = "./modules/network"

  prefix              = local.prefix
  location            = var.location
  resource_group_name = azurerm_resource_group.network.name
  hub_address_space   = var.hub_address_space
  hub_subnets         = var.hub_subnets
  spokes              = var.spokes
  tags                = local.tags
}

module "security" {
  source = "./modules/security"

  name                          = "kv-${replace(local.prefix, "-", "")}"
  location                      = var.location
  resource_group_name           = azurerm_resource_group.platform.name
  tenant_id                     = data.azurerm_client_config.current.tenant_id
  log_analytics_workspace_id    = module.observability.workspace_id
  public_network_access_enabled = var.key_vault_public_network_access_enabled
  tags                          = local.tags
}

data "azurerm_policy_definition" "allowed_locations" {
  count        = var.enable_allowed_locations_policy ? 1 : 0
  display_name = "Allowed locations"
}

resource "azurerm_subscription_policy_assignment" "allowed_locations" {
  count = var.enable_allowed_locations_policy ? 1 : 0

  name                 = "${local.prefix}-allowed-locations"
  display_name         = "${local.prefix}: allowed Azure regions"
  policy_definition_id = data.azurerm_policy_definition.allowed_locations[0].id
  subscription_id      = data.azurerm_client_config.current.subscription_id
  parameters = jsonencode({
    listOfAllowedLocations = {
      value = var.allowed_locations
    }
  })
}

