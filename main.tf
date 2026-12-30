resource "azurerm_network_security_group" "this" {
  name                = local.name
  resource_group_name = var.resource_group_name
  location            = var.location
  tags                = local.tags
}
