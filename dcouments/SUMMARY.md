# Azure Management Groups Terraform Module - Summary

## What This Module Does

This is a highly flexible Terraform module for creating and managing Azure Management Groups with support for:

1. **Default Azure Landing Zone Structure** - One-line configuration for standard ALZ hierarchy
2. **Custom Hierarchies** - Build any structure you need
3. **Incremental Growth** - Add new MGs to existing hierarchies without recreating
4. **Flexible Parent References** - Reference internal (within module) or external (existing) MGs

## Key Capabilities

### Default Structure
```hcl
use_default_alz_structure = true
```
Creates: Zappsec → Platform → Security, Connectivity, Management, Identity
Plus: Landing Zone, Decommissioned, Sandbox

### Custom Structure
```hcl
management_groups = {
  platform = { display_name = "Platform", parent_id = null, parent_key = null }
  security = { display_name = "Security", parent_id = null, parent_key = "platform" }
}
```

### Add to Existing
```hcl
create_root_management_group = false
management_groups = {
  new-mg = { display_name = "New MG", parent_id = "<existing-mg-id>", parent_key = null }
}
```

## Repository Structure

```
az-zappsec-tf-mg-module/
├── main.tf                    # Core logic with flexible parent resolution
├── variables.tf               # All input variables
├── outputs.tf                 # Module outputs
├── data.tf                    # Data sources for existing MGs
├── versions.tf                # Provider requirements
├── README.md                  # Comprehensive documentation
├── QUICK_START.md             # Quick start guide
├── LICENSE                    # MIT License
└── examples/
    ├── complete/              # Default structure example
    ├── custom-hierarchy/      # Custom hierarchy example
    └── add-to-existing/       # Extending existing hierarchy
```

## Usage from Values Repository

Your separate values repository structure:

```
az-zappsec-tf-values/
├── main.tf                    # Module invocation
├── variables.tf               # Variable declarations
├── terraform.tfvars           # Variable values
├── backend.tf                 # State configuration
└── environments/
    ├── dev/
    ├── staging/
    └── prod/
```

## Parent Resolution Logic

The module determines parent management groups in this order:

1. **parent_id** (highest priority) - Use external/existing MG ID
2. **parent_key** - Reference another MG in the same management_groups map
3. **default** - Use root MG (if created) or existing_parent_management_group_id

## Key Variables

| Variable | Purpose |
|----------|---------|
| `create_root_management_group` | Whether to create a new root MG |
| `use_default_alz_structure` | Use built-in ALZ structure |
| `management_groups` | Custom MG definitions |
| `existing_parent_management_group_id` | Parent for new MGs when not creating root |
| `subscription_associations` | Map subscriptions to MGs |

## Three Main Use Cases

### 1. Greenfield - Start with Default
```hcl
module "mgs" {
  source = "git::https://github.com/org/repo.git?ref=v2.0.0"
  create_root_management_group = true
  root_management_group_name = "zappsec"
  use_default_alz_structure = true
}
```

### 2. Greenfield - Custom Structure
```hcl
module "mgs" {
  source = "git::https://github.com/org/repo.git?ref=v2.0.0"
  create_root_management_group = true
  root_management_group_name = "zappsec"
  management_groups = { ... }
}
```

### 3. Extend Existing
```hcl
data "azurerm_management_group" "existing" { name = "platform" }
module "new_mgs" {
  source = "git::https://github.com/org/repo.git?ref=v2.0.0"
  create_root_management_group = false
  management_groups = {
    new-child = { display_name = "New", parent_id = data.azurerm_management_group.existing.id, parent_key = null }
  }
}
```

## Benefits

1. **Reusable** - Same module for initial setup and future additions
2. **Flexible** - Supports any hierarchy structure
3. **Safe** - Incremental additions without recreation
4. **Clean** - Module in one repo, values in another
5. **Production-Ready** - Proper typing, validation, documentation

## Version Recommendations

- Tag releases semantically (v1.0.0, v2.0.0, etc.)
- Pin to specific versions in production: `?ref=v2.0.0`
- Use `?ref=main` only for testing

## Getting Started

1. Push this module repository to GitHub
2. Create a values repository
3. Reference module: `source = "git::https://github.com/org/repo.git?ref=v2.0.0"`
4. Configure variables in `terraform.tfvars`
5. Deploy: `terraform init && terraform apply`

## Future Extensions

The module is designed to be called multiple times for:
- Adding new management groups incrementally
- Different teams managing different parts of the hierarchy
- Phased rollout of organizational changes
- A/B testing new structures

Simply call the module again with `create_root_management_group = false` and reference existing parent MGs.
