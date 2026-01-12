terraform {
  required_version = ">= 1.5.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.80"
    }
  }
}

provider "azurerm" {
  features {}
}

# Data source to reference existing management group
data "azurerm_management_group" "platform" {
  name = "platform" # Assumes 'platform' MG already exists
}

# Example: Adding new management groups to existing hierarchy
module "new_platform_mgs" {
  source = "../.."

  # Don't create a new root
  create_root_management_group = false

  # Add new management groups under existing 'platform' MG
  # Use parent_management_group_id to attach to existing external management groups
  management_groups = {
    cost-management = {
      display_name               = "Cost Management"
      parent_management_group_id = data.azurerm_management_group.platform.id # Full Azure resource ID
    }
    backup-dr = {
      display_name               = "Backup & DR"
      parent_management_group_id = data.azurerm_management_group.platform.id
    }
    monitoring = {
      display_name               = "Monitoring"
      parent_management_group_id = data.azurerm_management_group.platform.id
    }
  }

  subscription_associations = {
    cost-mgmt-sub = {
      subscription_id       = "/subscriptions/77777777-7777-7777-7777-777777777777"
      management_group_name = "cost-management"
    }
  }

  tags = {
    Environment = "Production"
    ManagedBy   = "Terraform"
    UpdatedBy   = "Platform Extensions"
  }
}

output "new_management_groups" {
  description = "Newly created management groups"
  value       = module.new_platform_mgs.management_group_details
}
