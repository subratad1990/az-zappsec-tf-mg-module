# Pattern: Central Management (RECOMMENDED)
# All subscription associations managed in MG configuration repo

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

# ============================================
# Management Groups with Central Associations
# ============================================

module "management_groups" {
  source = "../.."

  create_root_management_group = true
  root_management_group_name   = "zappsec"
  use_default_alz_structure    = true

  # CENTRAL DEFINITION: All subscription associations in one place
  # This provides single source of truth for organizational structure
  subscription_associations = {
    # Platform subscriptions
    security-prod = {
      subscription_id       = "/subscriptions/11111111-1111-1111-1111-111111111111"
      management_group_name = "security"
    }
    security-dev = {
      subscription_id       = "/subscriptions/11111111-2222-2222-2222-222222222222"
      management_group_name = "security"
    }
    connectivity-prod = {
      subscription_id       = "/subscriptions/22222222-1111-1111-1111-111111111111"
      management_group_name = "connectivity"
    }
    identity-prod = {
      subscription_id       = "/subscriptions/33333333-1111-1111-1111-111111111111"
      management_group_name = "identity"
    }
    management-prod = {
      subscription_id       = "/subscriptions/44444444-1111-1111-1111-111111111111"
      management_group_name = "management"
    }

    # Landing zone subscriptions
    workload-app1-prod = {
      subscription_id       = "/subscriptions/55555555-1111-1111-1111-111111111111"
      management_group_name = "landing-zone"
    }
    workload-app2-prod = {
      subscription_id       = "/subscriptions/66666666-1111-1111-1111-111111111111"
      management_group_name = "landing-zone"
    }

    # Sandbox
    sandbox-team1 = {
      subscription_id       = "/subscriptions/77777777-1111-1111-1111-111111111111"
      management_group_name = "sandbox"
    }
  }

  tags = {
    ManagedBy   = "Terraform"
    Repository  = "az-zappsec-tf-mg-config"
    Environment = "Production"
  }
}

# Benefits of this approach:
# 1. Easy to see entire organizational structure
# 2. Simple to audit compliance
# 3. Platform team controls placement
# 4. One state file for all associations
# 5. Easy to reorganize subscriptions

output "organizational_structure" {
  description = "Complete view of organization"
  value = {
    management_groups = module.management_groups.management_group_details
    associations      = module.management_groups.subscription_associations
  }
}
