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
  description = "Map of management groups to create. Each can specify parent_id (external) or parent_key (internal reference)."
  type = map(object({
    display_name = string
    parent_id    = optional(string) # ID of existing external parent MG
    parent_key   = optional(string) # Key reference to another MG in this map
  }))
  default = {}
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
