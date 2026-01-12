# Subscription Association Strategy

## The Question

Should subscription-to-management-group associations be:
1. **Managed by subscription pipeline** (calls this MG module for association)
2. **Managed centrally** (always use this MG module for associations)
3. **Hybrid approach** (dedicated subscription association module)

## Approach 1: Subscription Pipeline Manages Association

### How It Works
```hcl
# In subscription creation pipeline/module
module "new_subscription" {
  source = "git::https://subscription-module.git"
  # Creates subscription
}

module "associate_to_mg" {
  source = "git::https://mg-module.git"

  create_root_management_group = false
  management_groups            = {} # Don't create any MGs

  subscription_associations = {
    new-sub = {
      subscription_id       = module.new_subscription.id
      management_group_name = "platform" # Target MG
    }
  }
}
```

### Pros
- ✅ Self-contained subscription lifecycle
- ✅ Subscription owns its placement
- ✅ Easy to understand: "create sub, place in MG"
- ✅ Works well for dynamic subscription creation

### Cons
- ❌ Tight coupling between subscription and MG modules
- ❌ Multiple state files managing associations
- ❌ Difficult to see all associations in one place
- ❌ Association drift if subscription pipeline runs independently
- ❌ Complex dependency management

## Approach 2: Central Association Management (Recommended)

### How It Works
```hcl
# Subscription creation (separate repo/pipeline)
module "subscriptions" {
  source = "git::https://subscription-module.git"
  # Only creates subscriptions, no MG association
}

# MG module (separate repo/pipeline) - SINGLE SOURCE OF TRUTH
module "management_groups" {
  source = "git::https://mg-module.git"

  use_default_alz_structure = true

  subscription_associations = {
    security-prod = {
      subscription_id       = "/subscriptions/xxx" # From subscription output
      management_group_name = "security"
    }
    security-dev = {
      subscription_id       = "/subscriptions/yyy"
      management_group_name = "security"
    }
    connectivity-prod = {
      subscription_id       = "/subscriptions/zzz"
      management_group_name = "connectivity"
    }
  }
}
```

### Pros
- ✅ **Single source of truth** for all associations
- ✅ **Easy to audit**: See entire org structure in one place
- ✅ **Separation of concerns**: Subscriptions ≠ Organization structure
- ✅ **Easier compliance**: One place to validate placement rules
- ✅ **Better for governance**: Platform team controls placement
- ✅ **Simpler state management**: Associations in one state file
- ✅ **Easier to refactor**: Move subscriptions between MGs easily

### Cons
- ❌ Two-step process: Create sub → Update MG module
- ❌ Need to coordinate between teams/pipelines

## Approach 3: Dedicated Subscription Association Module (Alternative)

### How It Works
Create a third module specifically for associations:

```hcl
# 1. MG Module - creates hierarchy
module "management_groups" {
  source = "git::https://mg-module.git"
  use_default_alz_structure = true
}

# 2. Subscription Module - creates subscriptions
module "subscriptions" {
  source = "git::https://subscription-module.git"
  # Creates subscriptions
}

# 3. Association Module - dedicated to placement
module "subscription_placement" {
  source = "git::https://subscription-association-module.git"

  associations = {
    security-prod = {
      subscription_id       = module.subscriptions.security_prod_id
      management_group_id   = module.management_groups.management_group_ids["security"]
    }
  }
}
```

### Pros
- ✅ Clear separation of concerns
- ✅ Dedicated module for placement logic
- ✅ Can add complex placement rules/validation

### Cons
- ❌ Additional module to maintain
- ❌ More complex architecture
- ❌ Overkill for most use cases

## Recommended Approach: Central Management (Approach 2)

### Why This Is Best

1. **Organizational Perspective**
   - Management group structure = organizational hierarchy
   - Subscription placement = governance decision
   - Platform/Governance team should control this centrally

2. **Operational Benefits**
   - Easy to visualize entire org structure
   - Simple to audit compliance
   - Straightforward to reorganize

3. **State Management**
   - All MG-related state in one place
   - No distributed state for associations
   - Easier disaster recovery

4. **Real-World Pattern**
   - Aligns with Azure Landing Zone best practices
   - Matches enterprise governance models
   - Similar to AWS OU structure management

## Implementation Pattern

### Repository Structure

```
Repo 1: az-zappsec-tf-mg-module (Module - This Repo)
- Reusable module code

Repo 2: az-zappsec-tf-mg-config (Configuration/Values)
- main.tf → calls MG module
- subscription_associations.tfvars → all associations
- Pipeline to deploy

Repo 3: az-subscription-module (Subscription Creation)
- Module to create subscriptions
- NO association logic
- Outputs subscription IDs

Repo 4: az-subscription-config (Subscription Values)
- Creates subscriptions
- Outputs to be consumed by MG config repo
```

### Workflow

```
Step 1: Create/Update Subscriptions
  → Run subscription pipeline
  → Outputs subscription IDs
  → Store outputs (could be in Azure Key Vault, output file, etc.)

Step 2: Update MG Associations
  → Update subscription_associations in MG config repo
  → Run MG pipeline
  → Associates subscriptions to correct MGs
```

### Example Configuration

**Subscription Config Repo (creates subs only):**
```hcl
# outputs.tf
output "subscription_ids" {
  value = {
    security-prod     = azurerm_subscription.security_prod.subscription_id
    security-dev      = azurerm_subscription.security_dev.subscription_id
    connectivity-prod = azurerm_subscription.connectivity_prod.subscription_id
  }
}
```

**MG Config Repo (manages associations):**
```hcl
# subscription_associations.tfvars
subscription_associations = {
  security-prod = {
    subscription_id       = "/subscriptions/11111111-1111-1111-1111-111111111111"
    management_group_name = "security"
  }
  security-dev = {
    subscription_id       = "/subscriptions/22222222-2222-2222-2222-222222222222"
    management_group_name = "security"
  }
  connectivity-prod = {
    subscription_id       = "/subscriptions/33333333-3333-3333-3333-333333333333"
    management_group_name = "connectivity"
  }
}
```

## Alternative: Data Source Approach

If you want loose coupling, use data sources:

```hcl
# In MG config repo
data "azurerm_subscriptions" "all" {}

locals {
  # Define placement rules
  subscription_placement = {
    "security-prod-sub"     = "security"
    "connectivity-prod-sub" = "connectivity"
  }

  # Build associations dynamically
  subscription_associations = {
    for name, mg in local.subscription_placement :
    name => {
      subscription_id = [
        for s in data.azurerm_subscriptions.all.subscriptions :
        s.subscription_id if s.display_name == name
      ][0]
      management_group_name = mg
    }
  }
}

module "management_groups" {
  source = "git::https://mg-module.git"
  # ...
  subscription_associations = local.subscription_associations
}
```

## Decision Matrix

| Criteria | Subscription Pipeline | Central MG Module | Dedicated Module |
|----------|----------------------|-------------------|------------------|
| Single source of truth | ❌ Distributed | ✅ Centralized | ✅ Centralized |
| Governance control | ❌ Distributed | ✅ Platform team | ✅ Platform team |
| Audit visibility | ❌ Hard | ✅ Easy | ✅ Easy |
| State management | ❌ Complex | ✅ Simple | ⚠️ Medium |
| Implementation complexity | ⚠️ Medium | ✅ Simple | ❌ Complex |
| Team autonomy | ✅ High | ❌ Lower | ⚠️ Medium |
| Suitable for | Small orgs | Enterprise | Complex governance |

## Recommendation

**Use Approach 2: Central Association Management**

### Reasons:
1. **Governance**: Platform team controls organizational structure
2. **Simplicity**: One place to see all associations
3. **Maintainability**: Easier to audit and modify
4. **Scalability**: Works for both small and large organizations
5. **Best Practice**: Aligns with Azure Landing Zone patterns

### Make It Optional (Current Design is Good!)

Keep `subscription_associations` optional in the module (as it is now) to support:
- Initial MG deployment without subscriptions
- Teams who want to manage associations separately
- Flexibility for different use cases

### Module Change: None Required!

Your current module design already supports this perfectly:
```hcl
variable "subscription_associations" {
  description = "Map of subscriptions to associate with management groups"
  type = map(object({
    subscription_id       = string
    management_group_name = string
  }))
  default = {} # ← Optional, perfect!
}
```

## Summary

**Recommended Pattern:**
1. Subscription pipeline → Creates subscriptions only
2. MG config repo → Single source of truth for associations
3. MG module (this repo) → Supports optional associations (already does!)

**No module changes needed!** Your current design is flexible enough to support both patterns.
