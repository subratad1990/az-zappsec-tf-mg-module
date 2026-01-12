# Data source for existing management groups
# Use this when you need to reference existing MGs without managing them

data "azurerm_management_group" "existing" {
  for_each = toset(var.existing_management_group_names)

  name = each.value
}
