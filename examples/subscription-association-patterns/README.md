# Subscription Association Patterns

This directory demonstrates different patterns for managing subscription-to-management-group associations.

## Pattern Comparison

### Pattern 1: Central Management (RECOMMENDED)
**File**: `central-management.tf`

All subscription associations are defined in one place (MG configuration repo).

**Pros**:
- ✅ Single source of truth
- ✅ Easy to audit
- ✅ Platform team controls governance
- ✅ Simple state management
- ✅ Easy to reorganize

**Use When**:
- Enterprise/medium-large organizations
- Governance and compliance are important
- Platform team manages organizational structure
- You want clear visibility of entire org

**Example Structure**:
```
Repo 1: az-subscription-config
  - Creates subscriptions
  - Outputs subscription IDs
  - NO association logic

Repo 2: az-mg-config
  - Manages MG hierarchy
  - Defines ALL associations
  - Single source of truth
```

### Pattern 2: Subscription Pipeline Association
**File**: `subscription-pipeline-pattern.tf`

Each subscription associates itself when created.

**Pros**:
- ✅ Self-contained subscription lifecycle
- ✅ Team autonomy

**Cons**:
- ❌ Distributed state
- ❌ Hard to audit
- ❌ Tight coupling
- ❌ Complex reorganization

**Use When**:
- Small organizations (< 10 subs)
- High team autonomy required
- Subscription creation is rare
- No compliance requirements

## Recommendation

**Use Pattern 1: Central Management**

It provides:
1. Better governance
2. Easier compliance
3. Clearer organizational view
4. Simpler maintenance

## Implementation Guide

### Recommended Workflow

**Step 1: Create Subscriptions**
```hcl
# In subscription config repo
module "subscriptions" {
  source = "git::https://subscription-module.git"

  subscriptions = {
    security-prod = { ... }
    connectivity-prod = { ... }
  }
}

output "subscription_ids" {
  value = module.subscriptions.subscription_ids
}
```

**Step 2: Define Associations Centrally**
```hcl
# In MG config repo - subscription_associations.tfvars
subscription_associations = {
  security-prod = {
    subscription_id       = "/subscriptions/xxx"
    management_group_name = "security"
  }
  connectivity-prod = {
    subscription_id       = "/subscriptions/yyy"
    management_group_name = "connectivity"
  }
}
```

**Step 3: Apply MG Configuration**
```bash
cd mg-config-repo
terraform apply -var-file="subscription_associations.tfvars"
```

### Advanced: Data Source Pattern

For automatic discovery:

```hcl
# Automatically find and place subscriptions
data "azurerm_subscriptions" "all" {}

locals {
  # Define naming convention and placement rules
  subscription_placement_rules = {
    "security-prod"     = { mg = "security" }
    "connectivity-prod" = { mg = "connectivity" }
  }

  # Build associations based on subscription names
  auto_associations = {
    for sub in data.azurerm_subscriptions.all.subscriptions :
    sub.display_name => {
      subscription_id       = sub.subscription_id
      management_group_name = lookup(
        local.subscription_placement_rules,
        sub.display_name,
        "landing-zone" # default
      ).mg
    }
    if contains(keys(local.subscription_placement_rules), sub.display_name)
  }
}

module "management_groups" {
  source = "git::https://mg-module.git"
  # ...
  subscription_associations = local.auto_associations
}
```

## Module Design

The current module design supports both patterns perfectly:

```hcl
variable "subscription_associations" {
  description = "Map of subscriptions to associate with management groups"
  type = map(object({
    subscription_id       = string
    management_group_name = string
  }))
  default = {} # Optional - supports both patterns
}
```

**No changes needed!** The module is already flexible.

## Key Takeaway

Choose Pattern 1 (Central Management) unless you have specific reasons to use Pattern 2. The current module design supports both, so you can always change your approach later if needed.
