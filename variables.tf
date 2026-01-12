variable "create_root_management_group" {
  description = "Whether to create the root management group. Set to false if adding to existing hierarchy."
  type        = bool
  default     = true
}

variable "root_management_group_name" {
  description = "Name of the root management group (e.g., Zappsec). Required if create_root_management_group is true."
  type        = string
  default     = ""
}

variable "root_management_group_display_name" {
  description = "Display name of the root management group"
  type        = string
  default     = null
}

variable "existing_parent_management_group_id" {
  description = "ID of an existing parent management group. Use this when adding new management groups to an existing hierarchy."
  type        = string
  default     = null
}

variable "existing_management_group_names" {
  description = "List of existing management group names to reference (via data source) but not manage"
  type        = list(string)
  default     = []
}

variable "management_groups" {
  description = <<-EOT
    Map of custom management groups to create beyond the default ALZ structure.

    Each management group can specify its parent in one of three ways:
    1. parent_management_group_name: Reference another MG in this same map (e.g., "platform")
    2. parent_management_group_id: Full Azure resource ID of an existing external MG
    3. Neither: Will attach to the root MG (or existing_parent_management_group_id if specified)

    Example:
      custom_app_mg = {
        display_name = "Custom Applications"
        parent_management_group_name = "online"  # Attach under the "online" MG
      }
  EOT

  type = map(object({
    display_name                 = string
    parent_management_group_id   = optional(string) # Full Azure ID: /providers/Microsoft.Management/managementGroups/existing-mg
    parent_management_group_name = optional(string) # Simple name reference to another MG in this module (e.g., "platform", "online")
  }))
  default = {}

  validation {
    condition = alltrue([
      for k, v in var.management_groups :
      (v.parent_management_group_id == null || v.parent_management_group_name == null)
    ])
    error_message = "Each management group can only specify either 'parent_management_group_id' OR 'parent_management_group_name', not both."
  }
}

variable "use_default_alz_structure" {
  description = "Create default Azure Landing Zone structure (Platform with Security, Connectivity, Management children)"
  type        = bool
  default     = false
}

variable "default_structure_config" {
  description = "Configuration for default ALZ structure when use_default_alz_structure is true"
  type = object({
    level1_groups         = optional(list(string), ["platform", "landing-zone", "decommissioned", "sandbox"])
    platform_children     = optional(list(string), ["security", "connectivity", "management", "identity"])
    landing_zone_children = optional(list(string), ["online", "corp"])
  })
  default = {
    level1_groups         = ["platform", "landing-zone", "decommissioned", "sandbox"]
    platform_children     = ["security", "connectivity", "management", "identity"]
    landing_zone_children = ["online", "corp"]
  }
}

variable "subscription_associations" {
  description = "Map of subscriptions to associate with management groups"
  type = map(object({
    subscription_id       = string
    management_group_name = string # Key reference from any level
  }))
  default = {}
}

variable "tags" {
  description = "Tags to apply to management groups"
  type        = map(string)
  default     = {}
}
