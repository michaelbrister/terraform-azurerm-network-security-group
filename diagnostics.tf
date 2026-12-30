module "diagnostics" {
  source                     = "git::https://github.com/michaelbrister/terraform-azurerm-monitor-diagnostic-setting.git?ref=v0.1.0"
  count                      = var.monitoring.enabled && var.monitoring.diagnostics != null ? 1 : 0
  workload                   = var.workload
  environment                = var.environment
  location_short             = var.location_short
  instance                   = var.instance
  rule_name                  = "nsg"
  target_resource_id         = azurerm_network_security_group.this.id
  log_analytics_workspace_id = var.monitoring.diagnostics.workspace_id
  log_categories             = ["NetworkSecurityGroupEvent", "NetworkSecurityGroupRuleCounter"]
}
