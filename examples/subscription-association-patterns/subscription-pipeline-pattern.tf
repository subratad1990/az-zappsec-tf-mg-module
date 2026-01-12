# Pattern: Subscription Pipeline Association (NOT RECOMMENDED)
# Subscriptions associate themselves when created
# Included for comparison purposes only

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
# Simulated: Subscription Creation
# ============================================

# This would be in your subscription module/pipeline
resource "azurerm_subscription" "new_workload" {
  alias             = "workload-app3"
  subscription_name = "Workload App3 Production"
  # ... other config
}

# ============================================
# Association Immediately After Creation
# ============================================

# Call MG module ONLY for association
module "associate_new_subscription" {
  source = "../.."

  # Don't create any MGs
  create_root_management_group = false
  management_groups            = {}

  # Only associate this one subscription
  subscription_associations = {
    workload-app3-prod = {
      subscription_id       = azurerm_subscription.new_workload.id
      management_group_name = "landing-zone" # Target MG must exist
    }
  }
}

# ============================================
# Issues with This Approach:
# ============================================
# 1. State management: Association in subscription state file
# 2. Distributed: Can't see all associations in one place
# 3. Dependencies: Subscription pipeline depends on MG module
# 4. Drift: If MG module changes, subscription state is out of sync
# 5. Tight coupling: Subscription lifecycle tied to org structure
# 6. Complex rollbacks: Moving subscriptions between MGs is harder

# When This Pattern Might Work:
# - Very small organizations (< 10 subscriptions)
# - Subscription creation is rare
# - Teams have full autonomy over placement
# - No governance/compliance requirements
