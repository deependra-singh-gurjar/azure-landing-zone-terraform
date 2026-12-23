output "hub_vnet_id" {
  value = azurerm_virtual_network.hub.id
}

output "spoke_vnet_ids" {
  value = { for name, vnet in azurerm_virtual_network.spoke : name => vnet.id }
}

