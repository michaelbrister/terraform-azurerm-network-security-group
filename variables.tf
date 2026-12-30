variable "workload" {
  description = "Short workload or application name used in CAF naming (nsg-<workload>-<environment>[-<location_short>][-<instance>])."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9](?:[a-z0-9-]*[a-z0-9])?$", lower(var.workload))) && !strcontains(var.workload, "--")
    error_message = "workload must contain only alphanumeric characters and single hyphens, and cannot start or end with a hyphen."
  }
}

variable "environment" {
  description = "Environment identifier used in CAF naming and default tags (e.g., dev, test, stg, prod)."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9](?:[a-z0-9-]*[a-z0-9])?$", lower(var.environment))) && !strcontains(var.environment, "--")
    error_message = "environment must contain only alphanumeric characters and single hyphens, and cannot start or end with a hyphen."
  }
}

variable "location_short" {
  description = "Optional short Azure region code for CAF naming (e.g., eus, eus2, wus2, weu, neu, uks, cac). Omit to keep names shorter."
  type        = string
  default     = null

  validation {
    condition     = var.location_short == null ? true : can(regex("^[a-z0-9]{2,8}$", lower(var.location_short)))
    error_message = "location_short must be 2 to 8 alphanumeric characters (e.g., eus, eus2, weu)."
  }
}

variable "instance" {
  description = "Optional instance suffix for CAF naming when deploying multiple instances (e.g., 001, 01)."
  type        = string
  default     = null

  validation {
    condition     = var.instance == null ? true : can(regex("^[a-z0-9]{1,6}$", lower(var.instance)))
    error_message = "instance must be 1 to 6 alphanumeric characters (e.g., 001)."
  }
}

variable "name_override" {
  description = "Explicit resource name. Retain the nsg- prefix."
  type        = string
  default     = null
  validation {
    condition     = length(var.name_override == null ? local.generated_name : var.name_override) <= 60 && can(regex("^nsg-[a-z0-9]+(-[a-z0-9]+)*$", var.name_override == null ? local.generated_name : lower(var.name_override)))
    error_message = "Use a nsg- name of at most 60 characters with alphanumeric segments and single hyphens."
  }
}

variable "resource_group_name" {
  description = "Existing resource group that owns the resource."
  type        = string
  nullable    = false
}

variable "location" {
  description = "Azure region for the resource."
  type        = string
  nullable    = false
}

variable "enable_default_tags" {
  description = "When true, merges default CAF-aligned tags (Environment, Workload, ManagedBy) with var.tags."
  type        = bool
  default     = true
}

variable "tags" {
  description = "Map of resource tags to apply to the resources. Overrides default tags on matching keys."
  type        = map(string)
  default     = {}
}

variable "monitoring" {
  description = "Optional administrative alerts and notification groups."
  type = object({
    activity_alerts = optional(map(object({
      enabled          = optional(bool, true)
      operation_name   = string
      status           = optional(string)
      action_group_ids = optional(list(string))
    })), {})
    diagnostics      = optional(object({ workspace_id = string }))
    enabled          = optional(bool, true)
    action_group_ids = optional(list(string), [])
  })
  default  = {}
  nullable = false
}

variable "subnet_ids" {
  description = "Subnets associated with this resource. Use stable keys even when the IDs are not yet known."
  type        = map(string)
  default     = {}
  nullable    = false
  validation {
    condition     = length(distinct([for id in values(var.subnet_ids) : lower(id)])) == length(var.subnet_ids) && alltrue([for id in values(var.subnet_ids) : can(regex("(?i)^/subscriptions/[^/]+/resourceGroups/[^/]+/providers/Microsoft[.]Network/virtualNetworks/[^/]+/subnets/[^/]+$", id))])
    error_message = "Supply unique Azure resource IDs for subnet_ids."
  }
}

variable "rules" {
  description = "Security rules by name. Specify address prefixes and port numbers or ranges."
  type = map(object({
    priority              = number
    direction             = string
    access                = string
    protocol              = optional(string, "Tcp")
    description           = optional(string)
    source_addresses      = set(string)
    destination_addresses = optional(set(string), ["*"])
    source_ports          = optional(set(string), ["*"])
    destination_ports     = set(string)
  }))
  default  = {}
  nullable = false
  validation {
    condition = length(distinct([for r in var.rules : "${r.direction}-${r.priority}"])) == length(var.rules) && alltrue([for key, r in var.rules : try(
      trimspace(key) != "" && r.priority >= 100 && r.priority <= 4096 && floor(r.priority) == r.priority &&
      contains(["Inbound", "Outbound"], r.direction) && contains(["Allow", "Deny"], r.access) &&
      contains(["Tcp", "Udp", "Icmp", "Esp", "Ah", "*"], r.protocol) &&
      alltrue([for items in [r.source_addresses, r.destination_addresses, r.source_ports, r.destination_ports] :
      length(items) > 0 && !contains(items, "") && (length(items) == 1 || !contains(items, "*"))]) &&
      alltrue([for port in setunion(r.source_ports, r.destination_ports) : port == "*" || try(
      can(regex("^[0-9]+(-[0-9]+)?$", port)) && tonumber(split("-", port)[0]) <= tonumber(reverse(split("-", port))[0]) && tonumber(reverse(split("-", port))[0]) <= 65535, false)])
    , false)])
    error_message = "Use unique priorities of 100-4096 per direction, valid access and protocol values, nonempty addresses and ports from 0-65535. Use a wildcard alone."
  }
}
