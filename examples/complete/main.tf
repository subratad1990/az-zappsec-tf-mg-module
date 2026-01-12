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

# Example: Using Default ALZ Structure
module "management_groups_default" {
  source = "../.."

  create_root_management_group       = true
  root_management_group_name         = "zappsec"
  root_management_group_display_name = "Zappsec Organization"

  # Use built-in default structure
  use_default_alz_structure = true

  # Optional: Override default structure
  default_structure_config = {
    level1_groups         = ["platform", "landing-zone", "decommissioned", "sandbox"]
    platform_children     = ["security", "connectivity", "management", "identity"]
    landing_zone_children = ["online", "corp"]
  }

  # Associate subscriptions with management groups
  subscription_associations = {
    # Platform subscriptions
    security-prod = {
      subscription_id       = "/subscriptions/11111111-1111-1111-1111-111111111111"
      management_group_name = "security"
    }
    connectivity-prod = {
      subscription_id       = "/subscriptions/22222222-2222-2222-2222-222222222222"
      management_group_name = "connectivity"
    }
    management-prod = {
      subscription_id       = "/subscriptions/33333333-3333-3333-3333-333333333333"
      management_group_name = "management"
    }

    # Landing Zone subscriptions
    online-app1 = {
      subscription_id       = "/subscriptions/44444444-4444-4444-4444-444444444444"
      management_group_name = "online"
    }
    corp-app1 = {
      subscription_id       = "/subscriptions/55555555-5555-5555-5555-555555555555"
      management_group_name = "corp"
    }

    # Sandbox subscription
    sandbox-dev = {
      subscription_id       = "/subscriptions/66666666-6666-6666-6666-666666666666"
      management_group_name = "sandbox"
    }
  }

  tags = {
    Environment = "Production"
    ManagedBy   = "Terraform"
    Owner       = "Platform Team"
    Project     = "Zappsec Azure Landing Zone"
  }
}

# Outputs
output "root_management_group_id" {
  description = "ID of the root management group"
  value       = module.management_groups_default.root_management_group_id
}

output "management_group_ids" {
  description = "All management group IDs"
  value       = module.management_groups_default.management_group_ids
}

output "management_group_details" {
  description = "Detailed MG information"
  value       = module.management_groups_default.management_group_details
}
