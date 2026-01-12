# Quick Start Guide

This guide helps you get started quickly with the Azure Management Groups Terraform module.

## 1. Initial Setup - Default Structure (Recommended)

The fastest way to get started with the standard Azure Landing Zone structure:

### In your values repository:

**main.tf**
```hcl
module "management_groups" {
  source = "git::https://github.com/your-org/az-zappsec-tf-mg-module.git?ref=v2.0.0"

  create_root_management_group       = true
  root_management_group_name         = "zappsec"
  root_management_group_display_name = "Zappsec Organization"

  # Enable default structure: Platform > Security, Connectivity, Management, Identity
  use_default_alz_structure = true

  tags = {
    ManagedBy = "Terraform"
  }
}
```

This creates:
```
Zappsec
├── Platform
│   ├── Security
│   ├── Connectivity
│   ├── Management
│   └── Identity
├── Landing Zone
├── Decommissioned
└── Sandbox
```

## 2. Custom Structure

For a fully custom hierarchy:

```hcl
module "management_groups" {
  source = "git::https://github.com/your-org/az-zappsec-tf-mg-module.git?ref=v2.0.0"

  create_root_management_group = true
  root_management_group_name   = "zappsec"

  management_groups = {
    # Top level under root
    platform = {
      display_name = "Platform"
      parent_id    = null
      parent_key   = null
    }

    # Child of platform
    security = {
      display_name = "Security"
      parent_id    = null
      parent_key   = "platform" # References 'platform' above
    }
  }
}
```

## 3. Add to Existing Hierarchy

To add new management groups to an existing structure:

```hcl
data "azurerm_management_group" "existing_parent" {
  name = "platform"
}

module "new_mgs" {
  source = "git::https://github.com/your-org/az-zappsec-tf-mg-module.git?ref=v2.0.0"

  create_root_management_group = false # Don't create root

  management_groups = {
    monitoring = {
      display_name = "Monitoring"
      parent_id    = data.azurerm_management_group.existing_parent.id
      parent_key   = null
    }
  }
}
```

## 4. Associate Subscriptions

Add subscriptions to any management group:

```hcl
module "management_groups" {
  source = "..."

  # ... other config ...

  subscription_associations = {
    security-prod = {
      subscription_id       = "/subscriptions/11111111-1111-1111-1111-111111111111"
      management_group_name = "security" # Must match an MG key
    }
  }
}
```

## Common Patterns

### Pattern 1: Start with Defaults, Customize Later

**Initial deployment:**
```hcl
use_default_alz_structure = true
```

**Later, add custom MGs:**
Use a separate module invocation with `create_root_management_group = false`

### Pattern 2: Mix Default and Custom

```hcl
use_default_alz_structure = true

# Add extra MGs alongside defaults
management_groups = {
  innovation = {
    display_name = "Innovation"
    parent_id    = null # Goes under root
    parent_key   = null
  }
}
```

### Pattern 3: Completely Custom from Start

```hcl
use_default_alz_structure = false # or omit

management_groups = {
  # Define your entire hierarchy here
}
```

## Decision Matrix

| Scenario | Use This Approach |
|----------|-------------------|
| New deployment with standard structure | `use_default_alz_structure = true` |
| New deployment with custom structure | `management_groups = {...}` |
| Add to existing hierarchy | `create_root_management_group = false` + data source |
| Create nested hierarchy in one go | Use `parent_key` for internal references |
| Spread MGs across multiple states | Multiple module invocations with `create_root_management_group = false` |

## Examples Location

Check the `examples/` directory for complete working examples:
- `examples/complete/` - Default structure example
- `examples/custom-hierarchy/` - Custom hierarchy with nested structure
- `examples/add-to-existing/` - Adding to existing management groups

## Next Steps

1. Choose your approach from above
2. Update the module source to your repository URL
3. Configure your Azure backend for state storage
4. Run `terraform init`, `terraform plan`, `terraform apply`
5. Use outputs to reference MG IDs in other modules

## Getting Help

- See [README.md](README.md) for detailed documentation
- Check `examples/` for working code
- Review [variables.tf](variables.tf) for all available options
