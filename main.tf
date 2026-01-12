locals {
  # Build default ALZ structure if enabled
  default_level1_groups = var.use_default_alz_structure ? {
    for name in var.default_structure_config.level1_groups :
    name => {
      display_name                 = title(replace(name, "-", " "))
      parent_management_group_id   = null
      parent_management_group_name = null
    }
  } : {}

  default_level2_platform_groups = var.use_default_alz_structure ? {
    for name in var.default_structure_config.platform_children :
    name => {
      display_name                 = title(replace(name, "-", " "))
      parent_management_group_id   = null
      parent_management_group_name = "platform"
    }
  } : {}

  default_level2_landingzone_groups = var.use_default_alz_structure ? {
    for name in var.default_structure_config.landing_zone_children :
    name => {
      display_name                 = title(replace(name, "-", " "))
      parent_management_group_id   = null
      parent_management_group_name = "landing-zone"
    }
  } : {}

  # Merge default structure with user-provided management groups
  all_management_groups = merge(
    local.default_level1_groups,
    local.default_level2_platform_groups,
    local.default_level2_landingzone_groups,
    var.management_groups
  )

  # Determine the default parent ID
  default_parent_id = var.create_root_management_group ? azurerm_management_group.root[0].id : var.existing_parent_management_group_id

  # Build a map of management group keys to their IDs for internal parent references
  mg_id_map = {
    for k, v in azurerm_management_group.management_groups : k => v.id
  }
}

# Root Management Group (optional)
resource "azurerm_management_group" "root" {
  count = var.create_root_management_group ? 1 : 0

  name         = var.root_management_group_name
  display_name = var.root_management_group_display_name != null ? var.root_management_group_display_name : var.root_management_group_name
}

# Management Groups - Flexible structure
resource "azurerm_management_group" "management_groups" {
  for_each = local.all_management_groups

  name         = each.key
  display_name = each.value.display_name

  # Parent determination logic (priority order):
  # 1. If parent_management_group_id is specified → use the full Azure resource ID directly (for attaching to existing external MGs)
  # 2. If parent_management_group_name is specified → look up the ID from MGs created in this module
  # 3. Otherwise → use the default parent (root MG created by this module, or existing_parent_management_group_id)
  parent_management_group_id = (
    each.value.parent_management_group_id != null ? each.value.parent_management_group_id :
    each.value.parent_management_group_name != null ? local.mg_id_map[each.value.parent_management_group_name] :
    local.default_parent_id
  )

  depends_on = [azurerm_management_group.root]
}

# Subscription Associations
resource "azurerm_management_group_subscription_association" "subscriptions" {
  for_each = var.subscription_associations

  management_group_id = coalesce(
    try(local.mg_id_map[each.value.management_group_name], null),
    try(azurerm_management_group.root[0].id, null)
  )
  subscription_id = each.value.subscription_id

  depends_on = [
    azurerm_management_group.root,
    azurerm_management_group.management_groups
  ]
}
