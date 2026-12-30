output "id" {
  description = "Id."
  value       = azurerm_network_security_group.this.id
}

output "name" {
  description = "Name."
  value       = azurerm_network_security_group.this.name
}

output "rule_ids" {
  description = "Rule ids."
  value       = { for key, rule in azurerm_network_security_rule.this : key => rule.id }
}

output "diagnostic_setting_id" {
  description = "Diagnostic setting id."
  value       = one(module.diagnostics[*].id)
}

output "activity_alert_ids" {
  description = "Activity alert ids."
  value       = { for k, v in module.activity_alert : k => v.id }
}

output "subnet_association_ids" {
  description = "Subnet association ids."
  value       = { for key, v in azurerm_subnet_network_security_group_association.this : key => v.id }
}
