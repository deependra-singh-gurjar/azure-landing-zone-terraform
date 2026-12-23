locals {
  spoke_subnets = merge([
    for spoke_name, spoke in var.spokes : {
      for subnet_name, prefixes in spoke.subnets : "${spoke_name}.${subnet_name}" => {
        spoke_name  = spoke_name
        subnet_name = subnet_name
        prefixes    = prefixes
      }
    }
  ]...)
}

resource "azurerm_virtual_network" "hub" {
  name                = "vnet-${var.prefix}-hub"
  location            = var.location
  resource_group_name = var.resource_group_name
  address_space       = var.hub_address_space
  tags                = var.tags
}

resource "azurerm_network_security_group" "hub" {
  for_each = var.hub_subnets

  name                = "nsg-${var.prefix}-hub-${each.key}"
  location            = var.location
  resource_group_name = var.resource_group_name
  tags                = var.tags
}

resource "azurerm_subnet" "hub" {
  for_each = var.hub_subnets

  name                 = "snet-${each.key}"
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.hub.name
  address_prefixes     = each.value
}

resource "azurerm_subnet_network_security_group_association" "hub" {
  for_each = var.hub_subnets

  subnet_id                 = azurerm_subnet.hub[each.key].id
  network_security_group_id = azurerm_network_security_group.hub[each.key].id
}

resource "azurerm_virtual_network" "spoke" {
  for_each = var.spokes

  name                = "vnet-${var.prefix}-${each.key}"
  location            = var.location
  resource_group_name = var.resource_group_name
  address_space       = each.value.address_space
  tags                = merge(var.tags, { spoke = each.key })
}

resource "azurerm_network_security_group" "spoke" {
  for_each = local.spoke_subnets

  name                = "nsg-${var.prefix}-${each.value.spoke_name}-${each.value.subnet_name}"
  location            = var.location
  resource_group_name = var.resource_group_name
  tags                = merge(var.tags, { spoke = each.value.spoke_name })
}

resource "azurerm_subnet" "spoke" {
  for_each = local.spoke_subnets

  name                 = "snet-${each.value.subnet_name}"
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.spoke[each.value.spoke_name].name
  address_prefixes     = each.value.prefixes
}

resource "azurerm_subnet_network_security_group_association" "spoke" {
  for_each = local.spoke_subnets

  subnet_id                 = azurerm_subnet.spoke[each.key].id
  network_security_group_id = azurerm_network_security_group.spoke[each.key].id
}

resource "azurerm_virtual_network_peering" "hub_to_spoke" {
  for_each = azurerm_virtual_network.spoke

  name                         = "peer-hub-to-${each.key}"
  resource_group_name          = var.resource_group_name
  virtual_network_name         = azurerm_virtual_network.hub.name
  remote_virtual_network_id    = each.value.id
  allow_virtual_network_access = true
  allow_forwarded_traffic      = true
}

resource "azurerm_virtual_network_peering" "spoke_to_hub" {
  for_each = azurerm_virtual_network.spoke

  name                         = "peer-${each.key}-to-hub"
  resource_group_name          = var.resource_group_name
  virtual_network_name         = each.value.name
  remote_virtual_network_id    = azurerm_virtual_network.hub.id
  allow_virtual_network_access = true
  allow_forwarded_traffic      = true
}

