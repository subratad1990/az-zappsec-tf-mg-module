# Subscription Association Decision Tree

## Quick Decision Guide

```
START: Where should subscription associations be managed?
│
├─ Do you have < 10 subscriptions?
│  │
│  ├─ YES → Are subscriptions rarely created/moved?
│  │  │
│  │  ├─ YES → Pattern 2: Subscription Pipeline (acceptable)
│  │  │        BUT Pattern 1 is still better for future growth
│  │  │
│  │  └─ NO → Pattern 1: Central Management ✅
│  │
│  └─ NO → Pattern 1: Central Management ✅
│
├─ Do you need governance/compliance visibility?
│  │
│  ├─ YES → Pattern 1: Central Management ✅
│  │
│  └─ NO → Continue...
│
├─ Do you need to audit org structure regularly?
│  │
│  ├─ YES → Pattern 1: Central Management ✅
│  │
│  └─ NO → Continue...
│
├─ Do multiple teams create subscriptions?
│  │
│  ├─ YES → Pattern 1: Central Management ✅
│  │         (Avoids conflicts and drift)
│  │
│  └─ NO → Continue...
│
└─ Is this an enterprise environment?
   │
   ├─ YES → Pattern 1: Central Management ✅
   │
   └─ NO → Pattern 2: Subscription Pipeline (acceptable)
           BUT Pattern 1 is more scalable
```

## Pattern 1: Central Management ✅ RECOMMENDED

### Use When:
- ✅ Enterprise or growing organization
- ✅ Governance is important
- ✅ Need audit trail
- ✅ Platform team exists
- ✅ Want single source of truth
- ✅ Need to reorganize subscriptions
- ✅ Compliance requirements

### Implementation:
```hcl
# MG Config Repo - subscription_associations.tfvars
subscription_associations = {
  security-prod = {
    subscription_id       = "/subscriptions/xxx"
    management_group_name = "security"
  }
}
```

### Workflow:
1. Subscription team creates subscriptions
2. Outputs subscription IDs
3. Platform team updates MG config with associations
4. Deploy MG config

## Pattern 2: Subscription Pipeline

### Use When:
- ⚠️ Small organization (< 10 subs)
- ⚠️ Subscription creation is rare
- ⚠️ High team autonomy needed
- ⚠️ No compliance requirements
- ⚠️ Simple organizational structure

### Implementation:
```hcl
# In subscription pipeline
module "associate" {
  source = "git::https://mg-module.git"
  create_root_management_group = false
  management_groups = {}
  subscription_associations = {
    new-sub = { subscription_id = ..., management_group_name = "landing-zone" }
  }
}
```

### Workflow:
1. Create subscription
2. Immediately call MG module for association
3. Done (but state is distributed)

## Real-World Scenarios

### Scenario A: Large Enterprise (100+ subscriptions)
**Recommendation**: Pattern 1 (Central Management)

**Reason**:
- Need governance visibility
- Multiple teams create subscriptions
- Compliance requirements (SOC2, ISO27001)
- Regular audits needed
- Subscription reorganization happens

**Implementation**:
```
Repo: mg-config (Platform Team)
- Defines entire org structure
- All associations in one place
- GitOps workflow with PR reviews
- Audit trail via git history
```

### Scenario B: Startup (5 subscriptions, rarely change)
**Recommendation**: Pattern 1 still better, but Pattern 2 acceptable

**Reason**:
- Pattern 1 is still simpler long-term
- But Pattern 2 won't cause issues at small scale
- Consider future growth

**Implementation**:
Either pattern works, but Pattern 1 avoids refactoring later

### Scenario C: Multi-Team Organization
**Recommendation**: Pattern 1 (Central Management) - MANDATORY

**Reason**:
- Prevents conflicts between teams
- Clear ownership: Platform team owns structure
- Teams own subscriptions, not placement
- Governance and compliance

## Your Current Situation

Based on your requirements:
- Building layered MG structure
- Separate subscription module planned
- Professional/enterprise use case

**RECOMMENDATION**: Pattern 1 (Central Management)

### Why:
1. You're building proper IaC separation (MG module, subscription module)
2. Layered structure implies governance needs
3. Platform team (you) should control organizational structure
4. Easier to maintain as you grow

## Module Design: Already Perfect ✅

Your module already supports both patterns optimally:

```hcl
# Current design
variable "subscription_associations" {
  description = "Map of subscriptions to associate with management groups"
  type = map(object({
    subscription_id       = string
    management_group_name = string
  }))
  default = {} # ← Optional, perfect for both patterns!
}
```

**No changes needed!**

## Implementation Recommendation

### Phase 1: Initial MG Setup
```hcl
module "management_groups" {
  source = "git::https://mg-module.git?ref=v2.0.0"

  create_root_management_group = true
  root_management_group_name   = "zappsec"
  use_default_alz_structure    = true

  # Start with empty associations
  subscription_associations = {}
}
```

### Phase 2: Add Subscriptions Centrally
```hcl
module "management_groups" {
  source = "git::https://mg-module.git?ref=v2.0.0"

  # Same as Phase 1...

  # Add associations as subscriptions are created
  subscription_associations = {
    security-prod = {
      subscription_id       = var.security_prod_subscription_id
      management_group_name = "security"
    }
    # Add more as needed
  }
}
```

### Phase 3: Automation (Optional)
```hcl
# Auto-discover subscriptions and place based on naming convention
data "azurerm_subscriptions" "all" {}

locals {
  auto_associations = {
    for sub in data.azurerm_subscriptions.all.subscriptions :
    sub.display_name => {
      subscription_id       = sub.subscription_id
      management_group_name = regex("^(security|connectivity|identity|management)-", sub.display_name)[0]
    }
    if can(regex("^(security|connectivity|identity|management)-", sub.display_name))
  }
}
```

## Summary

**Answer to Your Question**:

**Use this MG module to manage ALL subscription associations centrally (Pattern 1).**

**Don't** call the MG module from subscription pipelines for association.

**Workflow**:
1. Subscription pipeline → Creates subscriptions only
2. MG config repo → Single source of truth for ALL associations
3. Your MG module (current design) → Handles associations perfectly ✅

**Your module needs zero changes** - it's already designed optimally for this pattern!
