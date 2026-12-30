resource "azurerm_network_security_rule" "this" {
  for_each                     = var.rules
  name                         = each.key
  network_security_group_name  = azurerm_network_security_group.this.name
  resource_group_name          = var.resource_group_name
  priority                     = each.value.priority
  direction                    = each.value.direction
  access                       = each.value.access
  protocol                     = each.value.protocol
  description                  = each.value.description
  source_address_prefix        = length(each.value.source_addresses) == 1 ? one(each.value.source_addresses) : null
  source_address_prefixes      = length(each.value.source_addresses) > 1 ? each.value.source_addresses : null
  source_port_range            = length(each.value.source_ports) == 1 ? one(each.value.source_ports) : null
  source_port_ranges           = length(each.value.source_ports) > 1 ? each.value.source_ports : null
  destination_address_prefix   = length(each.value.destination_addresses) == 1 ? one(each.value.destination_addresses) : null
  destination_address_prefixes = length(each.value.destination_addresses) > 1 ? each.value.destination_addresses : null
  destination_port_range       = length(each.value.destination_ports) == 1 ? one(each.value.destination_ports) : null
  destination_port_ranges      = length(each.value.destination_ports) > 1 ? each.value.destination_ports : null
}
