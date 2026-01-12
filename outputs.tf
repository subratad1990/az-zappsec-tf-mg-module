output "root_management_group_id" {
  description = "ID of the root management group (if created)"
  value       = var.create_root_management_group ? azurerm_management_group.root[0].id : null
}

output "root_management_group_name" {
  description = "Name of the root management group (if created)"
  value       = var.create_root_management_group ? azurerm_management_group.root[0].name : null
}

output "management_group_ids" {
  description = "Map of all created management group names to their IDs"
  value       = { for k, v in azurerm_management_group.management_groups : k => v.id }
}

output "management_group_details" {
  description = "Detailed information about all created management groups"
  value = {
    for k, v in azurerm_management_group.management_groups : k => {
      id           = v.id
      name         = v.name
      display_name = v.display_name
      parent_id    = v.parent_management_group_id
    }
  }
}

output "subscription_associations" {
  description = "Map of subscription associations"
  value = {
    for k, v in azurerm_management_group_subscription_association.subscriptions :
    k => {
      subscription_id     = v.subscription_id
      management_group_id = v.management_group_id
    }
  }
}

output "existing_management_groups" {
  description = "Map of existing management groups referenced via data source"
  value       = { for k, v in data.azurerm_management_group.existing : k => v.id }
}
