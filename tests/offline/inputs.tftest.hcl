variables {
  workload            = "orders"
  environment         = "dev"
  resource_group_name = "rg-orders"
  location            = "eastus"
}
run "naming" {
  command = plan
  assert {
    condition     = local.name == "${local.caf_prefix}-orders-dev"
    error_message = "Check generated name."
  }
}
run "invalid_rules" {
  command = plan
  variables { rules = { one = { priority = 100, direction = "Inbound", access = "Allow", source_addresses = ["10.20.1.0/24"], destination_ports = ["443", "8443"] }, two = { priority = 100, direction = "Inbound", access = "Allow", source_addresses = ["10.20.1.0/24"], destination_ports = ["443", "8443"] } } }
  expect_failures = [var.rules]
}
run "invalid_subnet_ids" {
  command = plan
  variables { subnet_ids = { a = "bad" } }
  expect_failures = [var.subnet_ids]
}
