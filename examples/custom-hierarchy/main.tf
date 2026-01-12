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

# Example: Custom Hierarchy with internal parent references
module "custom_management_groups" {
  source = "../.."

  create_root_management_group       = true
  root_management_group_name         = "zappsec"
  root_management_group_display_name = "Zappsec Organization"

  # Custom management group structure
  # Note: Management groups without a parent will attach to the root MG
  management_groups = {
    # Level 1 - directly under root (no parent specified = uses root)
    platform = {
      display_name = "Platform"
    }
    landing-zone = {
      display_name = "Landing Zone"
    }
    sandbox = {
      display_name = "Sandbox"
    }

    # Level 2 - children of platform
    # Use parent_management_group_name to reference another MG in this module
    security = {
      display_name                 = "Security"
      parent_management_group_name = "platform" # Simple name reference
    }
    connectivity = {
      display_name                 = "Connectivity"
      parent_management_group_name = "platform"
    }
    management = {
      display_name                 = "Management"
      parent_management_group_name = "platform"
    }
    identity = {
      display_name                 = "Identity"
      parent_management_group_name = "platform"
    }

    # Level 2 - children of landing-zone
    corp = {
      display_name                 = "Corp"
      parent_management_group_name = "landing-zone"
    }
    online = {
      display_name                 = "Online"
      parent_management_group_name = "landing-zone"
    }

    # Level 3 - children of corp (multi-level nesting)
    prod-corp = {
      display_name                 = "Production Corp"
      parent_management_group_name = "corp" # Corp is itself a child of landing-zone
    }
    dev-corp = {
      display_name                 = "Development Corp"
      parent_management_group_name = "corp"
    }
  }

  subscription_associations = {
    security-prod = {
      subscription_id       = "/subscriptions/11111111-1111-1111-1111-111111111111"
      management_group_name = "security"
    }
    prod-workload = {
      subscription_id       = "/subscriptions/55555555-5555-5555-5555-555555555555"
      management_group_name = "prod-corp"
    }
  }

  tags = {
    Environment = "Production"
    ManagedBy   = "Terraform"
  }
}

output "all_mgs" {
  description = "All created management groups"
  value       = module.custom_management_groups.management_group_details
}
