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
  management_groups = {
    # Level 1 - directly under root
    platform = {
      display_name = "Platform"
      parent_id    = null # Uses root as parent
      parent_key   = null
    }
    landing-zone = {
      display_name = "Landing Zone"
      parent_id    = null
      parent_key   = null
    }
    sandbox = {
      display_name = "Sandbox"
      parent_id    = null
      parent_key   = null
    }

    # Level 2 - children of platform (using parent_key)
    security = {
      display_name = "Security"
      parent_id    = null
      parent_key   = "platform" # References the 'platform' key above
    }
    connectivity = {
      display_name = "Connectivity"
      parent_id    = null
      parent_key   = "platform"
    }
    management = {
      display_name = "Management"
      parent_id    = null
      parent_key   = "platform"
    }
    identity = {
      display_name = "Identity"
      parent_id    = null
      parent_key   = "platform"
    }

    # Level 2 - children of landing-zone
    corp = {
      display_name = "Corp"
      parent_id    = null
      parent_key   = "landing-zone"
    }
    online = {
      display_name = "Online"
      parent_id    = null
      parent_key   = "landing-zone"
    }

    # Level 3 - children of corp
    prod-corp = {
      display_name = "Production Corp"
      parent_id    = null
      parent_key   = "corp" # References 'corp' which is a child of landing-zone
    }
    dev-corp = {
      display_name = "Development Corp"
      parent_id    = null
      parent_key   = "corp"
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
