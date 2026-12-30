# Azure network security group

Creates an NSG with Azure default rules and optional named rules. Rule names are stable keys. Priorities must be unique per direction. Use a single service tag or one or more address prefixes. Bind subnets here or pass the ID to a VM for NIC-level attachment. Review both inbound and outbound rules before deployment.

See [basic](examples/basic) and [complete](examples/complete) for examples. Replace sample resource IDs and address ranges before use.

## Usage

Place the calling root beside this module, configure AzureRM there and replace the sample values.

```hcl
module "network_security_group" {
  source              = "../terraform-azurerm-network-security-group"
  workload            = "orders"
  environment         = "dev"
  resource_group_name = "rg-orders"
  location            = "eastus"
}
```

## Development

Terraform downloads these monitoring modules from GitHub at v0.1.0 during initialization.

- `terraform-azurerm-monitor-activity-log-alert`
- `terraform-azurerm-monitor-diagnostic-setting`

Run `make test` for offline checks, `make test-integration` for mocked provider plans and example validation, and `make check` for formatting, validation, TFLint, Trivy, documentation and tests. Refresh documentation with `make docs`. No live deployment is required.

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.9.0 |
| <a name="requirement_azurerm"></a> [azurerm](#requirement\_azurerm) | ~> 4.81 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_azurerm"></a> [azurerm](#provider\_azurerm) | ~> 4.81 |

## Modules

| Name | Source | Version |
| ---- | ------ | ------- |
| <a name="module_activity_alert"></a> [activity\_alert](#module\_activity\_alert) | git::https://github.com/michaelbrister/terraform-azurerm-monitor-activity-log-alert.git | v0.1.0 |
| <a name="module_diagnostics"></a> [diagnostics](#module\_diagnostics) | git::https://github.com/michaelbrister/terraform-azurerm-monitor-diagnostic-setting.git | v0.1.0 |

## Resources

| Name | Type |
| ---- | ---- |
| [azurerm_network_security_group.this](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/network_security_group) | resource |
| [azurerm_network_security_rule.this](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/network_security_rule) | resource |
| [azurerm_subnet_network_security_group_association.this](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/subnet_network_security_group_association) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_enable_default_tags"></a> [enable\_default\_tags](#input\_enable\_default\_tags) | When true, merges default CAF-aligned tags (Environment, Workload, ManagedBy) with var.tags. | `bool` | `true` | no |
| <a name="input_environment"></a> [environment](#input\_environment) | Environment identifier used in CAF naming and default tags (e.g., dev, test, stg, prod). | `string` | n/a | yes |
| <a name="input_instance"></a> [instance](#input\_instance) | Optional instance suffix for CAF naming when deploying multiple instances (e.g., 001, 01). | `string` | `null` | no |
| <a name="input_location"></a> [location](#input\_location) | Azure region for the resource. | `string` | n/a | yes |
| <a name="input_location_short"></a> [location\_short](#input\_location\_short) | Optional short Azure region code for CAF naming (e.g., eus, eus2, wus2, weu, neu, uks, cac). Omit to keep names shorter. | `string` | `null` | no |
| <a name="input_monitoring"></a> [monitoring](#input\_monitoring) | Optional administrative alerts and notification groups. | <pre>object({<br/>    activity_alerts = optional(map(object({<br/>      enabled          = optional(bool, true)<br/>      operation_name   = string<br/>      status           = optional(string)<br/>      action_group_ids = optional(list(string))<br/>    })), {})<br/>    diagnostics      = optional(object({ workspace_id = string }))<br/>    enabled          = optional(bool, true)<br/>    action_group_ids = optional(list(string), [])<br/>  })</pre> | `{}` | no |
| <a name="input_name_override"></a> [name\_override](#input\_name\_override) | Explicit resource name. Retain the nsg- prefix. | `string` | `null` | no |
| <a name="input_resource_group_name"></a> [resource\_group\_name](#input\_resource\_group\_name) | Existing resource group that owns the resource. | `string` | n/a | yes |
| <a name="input_rules"></a> [rules](#input\_rules) | Security rules by name. Specify address prefixes and port numbers or ranges. | <pre>map(object({<br/>    priority              = number<br/>    direction             = string<br/>    access                = string<br/>    protocol              = optional(string, "Tcp")<br/>    description           = optional(string)<br/>    source_addresses      = set(string)<br/>    destination_addresses = optional(set(string), ["*"])<br/>    source_ports          = optional(set(string), ["*"])<br/>    destination_ports     = set(string)<br/>  }))</pre> | `{}` | no |
| <a name="input_subnet_ids"></a> [subnet\_ids](#input\_subnet\_ids) | Subnets associated with this resource. Use stable keys even when the IDs are not yet known. | `map(string)` | `{}` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Map of resource tags to apply to the resources. Overrides default tags on matching keys. | `map(string)` | `{}` | no |
| <a name="input_workload"></a> [workload](#input\_workload) | Short workload or application name used in CAF naming (nsg-<workload>-<environment>[-<location\_short>][-<instance>]). | `string` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_activity_alert_ids"></a> [activity\_alert\_ids](#output\_activity\_alert\_ids) | Activity alert ids. |
| <a name="output_diagnostic_setting_id"></a> [diagnostic\_setting\_id](#output\_diagnostic\_setting\_id) | Diagnostic setting id. |
| <a name="output_id"></a> [id](#output\_id) | Id. |
| <a name="output_name"></a> [name](#output\_name) | Name. |
| <a name="output_rule_ids"></a> [rule\_ids](#output\_rule\_ids) | Rule ids. |
| <a name="output_subnet_association_ids"></a> [subnet\_association\_ids](#output\_subnet\_association\_ids) | Subnet association ids. |
<!-- END_TF_DOCS -->