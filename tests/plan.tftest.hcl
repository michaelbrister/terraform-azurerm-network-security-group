mock_provider "azurerm" {}
variables {
  workload            = "orders"
  environment         = "dev"
  resource_group_name = "rg-orders"
  location            = "eastus"
}
run "defaults" {
  command = plan
  assert {
    condition     = length(output.rule_ids) == 0 && length(output.subnet_association_ids) == 0
    error_message = "Unexpected defaults configuration."
  }
}
run "complete" {
  command = plan
  variables {
    subnet_ids = { workloads = "/subscriptions/11111111-1111-4111-8111-111111111111/resourceGroups/rg-orders/providers/Microsoft.Network/virtualNetworks/vnet-orders/subnets/workloads" }
    rules      = { https = { priority = 100, direction = "Inbound", access = "Allow", source_addresses = ["10.20.1.0/24"], destination_ports = ["443", "8443"] } }
    monitoring = { diagnostics = { workspace_id = "/subscriptions/11111111-1111-4111-8111-111111111111/resourceGroups/rg-orders/providers/Microsoft.OperationalInsights/workspaces/law-orders" } }
  }
  assert {
    condition     = length(azurerm_network_security_rule.this["https"].destination_port_ranges) == 2 && length(output.subnet_association_ids) == 1 && length(module.diagnostics) == 1
    error_message = "Unexpected complete configuration."
  }
}
