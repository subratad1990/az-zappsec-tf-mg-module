# Azure Management Groups Terraform Module

A highly flexible and reusable Terraform module for creating hierarchical Azure Management Groups with support for multi-level organizational structures.

## Features

- **Default ALZ Structure**: Built-in Azure Landing Zone structure with Security, Connectivity, Management groups
- **Fully Customizable**: Create any hierarchy structure you need
- **Incremental Growth**: Add new management groups to existing hierarchies without recreation
- **Parent Flexibility**: Reference internal or external parent management groups
- **Subscription Association**: Automatically associate subscriptions with management groups
- **Reusable Design**: Clean module structure for use across multiple environments
- **Type Safety**: Strongly typed variables with validation

## Architecture

This module supports creating a hierarchical management group structure:

### Default Structure (when `use_default_alz_structure = true`)

```
Zappsec (Root)
├── Platform
│   ├── Security
│   ├── Connectivity
│   ├── Identity
│   └── Management
├── Landing Zone
├── Decommissioned
└── Sandbox
```

### Custom Structure (fully flexible)
You can create any hierarchy using the `management_groups` variable.

## Usage Scenarios

### Scenario 1: Create Complete Hierarchy with Default Structure

Use this when setting up a new Azure Landing Zone with standard structure:

```hcl
module "management_groups" {
  source = "git::https://github.com/your-org/az-zappsec-tf-mg-module.git?ref=v1.0.0"

  # Create root MG
  create_root_management_group       = true
  root_management_group_name         = "zappsec"
  root_management_group_display_name = "Zappsec Organization"

  # Use default ALZ structure (Platform, Landing Zone, Sandbox, Decommissioned)
  # With Security, Connectivity, Management, Identity under Platform
  use_default_alz_structure = true

  # Optional: customize default structure
  default_structure_config = {
    level1_groups     = ["platform", "landing-zone", "decommissioned", "sandbox"]
    platform_children = ["security", "connectivity", "management", "identity"]
  }

  subscription_associations = {
    security-prod = {
      subscription_id       = "/subscriptions/11111111-1111-1111-1111-111111111111"
      management_group_name = "security"
    }
  }

  tags = {
    Environment = "Production"
    ManagedBy   = "Terraform"
  }
}
```

### Scenario 2: Create Custom Hierarchy

Use this for fully custom management group structures:

```hcl
module "management_groups" {
  source = "git::https://github.com/your-org/az-zappsec-tf-mg-module.git?ref=v1.0.0"

  create_root_management_group       = true
  root_management_group_name         = "zappsec"
  root_management_group_display_name = "Zappsec Organization"

  # Custom management groups
  management_groups = {
    # Level 1 - directly under root
    platform = {
      display_name = "Platform"
      parent_id    = null # Will use root as parent
      parent_key   = null
    }
    workloads = {
      display_name = "Workloads"
      parent_id    = null
      parent_key   = null
    }

    # Level 2 - children using parent_key for internal references
    security = {
      display_name = "Security"
      parent_id    = null
      parent_key   = "platform" # References 'platform' key above
    }
    connectivity = {
      display_name = "Connectivity"
      parent_id    = null
      parent_key   = "platform"
    }
    prod-workloads = {
      display_name = "Production Workloads"
      parent_id    = null
      parent_key   = "workloads"
    }
    dev-workloads = {
      display_name = "Development Workloads"
      parent_id    = null
      parent_key   = "workloads"
    }
  }

  tags = {
    Environment = "Production"
    ManagedBy   = "Terraform"
  }
}
```

### Scenario 3: Add New Management Groups to Existing Hierarchy

Use this to extend an existing management group structure:

```hcl
# Data source to get existing root MG
data "azurerm_management_group" "existing_root" {
  name = "zappsec"
}

module "new_management_groups" {
  source = "git::https://github.com/your-org/az-zappsec-tf-mg-module.git?ref=v1.0.0"

  # Don't create a new root, use existing
  create_root_management_group = false

  # Reference existing management group names for lookups
  existing_management_group_names = ["platform", "security"]

  # Add new management groups
  management_groups = {
    # New top-level MG under existing root
    innovation = {
      display_name = "Innovation"
      parent_id    = data.azurerm_management_group.existing_root.id # External reference
      parent_key   = null
    }

    # New child under existing 'platform' MG
    monitoring = {
      display_name = "Monitoring"
      parent_id    = data.azurerm_management_group.existing_root.id # You'd need the platform ID
      parent_key   = null
    }
  }

  tags = {
    Environment = "Production"
    ManagedBy   = "Terraform"
  }
}
```

### Scenario 4: Add Child to Specific Existing Parent

```hcl
data "azurerm_management_group" "platform" {
  name = "platform"
}

module "platform_extensions" {
  source = "git::https://github.com/your-org/az-zappsec-tf-mg-module.git?ref=v1.0.0"

  create_root_management_group = false

  management_groups = {
    cost-management = {
      display_name = "Cost Management"
      parent_id    = data.azurerm_management_group.platform.id
      parent_key   = null
    }
    backup = {
      display_name = "Backup & DR"
      parent_id    = data.azurerm_management_group.platform.id
      parent_key   = null
    }
  }
}
```

### Using with Remote Values Repository

In your separate values repository, create a `terraform.tfvars` or use variable files:

**Option A: Using Default Structure**

`terraform.tfvars`:
```hcl
create_root_management_group       = true
root_management_group_name         = "zappsec"
root_management_group_display_name = "Zappsec Organization"
use_default_alz_structure          = true

subscription_associations = {
  security-prod = {
    subscription_id       = "/subscriptions/11111111-1111-1111-1111-111111111111"
    management_group_name = "security"
  }
  connectivity-prod = {
    subscription_id       = "/subscriptions/22222222-2222-2222-2222-222222222222"
    management_group_name = "connectivity"
  }
}

tags = {
  Environment = "Production"
  ManagedBy   = "Terraform"
  Owner       = "Platform Team"
}
```

**Option B: Custom Structure**

`terraform.tfvars`:
```hcl
create_root_management_group       = true
root_management_group_name         = "zappsec"
root_management_group_display_name = "Zappsec Organization"

management_groups = {
  platform = {
    display_name = "Platform"
    parent_id    = null
    parent_key   = null
  }
  security = {
    display_name = "Security"
    parent_id    = null
    parent_key   = "platform"
  }
  connectivity = {
    display_name = "Connectivity"
    parent_id    = null
    parent_key   = "platform"
  }
}

tags = {
  Environment = "Production"
  ManagedBy   = "Terraform"
}
```

**main.tf (in your values repository)**
```hcl
terraform {
  required_version = ">= 1.5.0"

  backend "azurerm" {
    resource_group_name  = "terraform-state-rg"
    storage_account_name = "tfstatestorage"
    container_name       = "tfstate"
    key                  = "management-groups.tfstate"
  }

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

module "management_groups" {
  source = "git::https://github.com/your-org/az-zappsec-tf-mg-module.git?ref=v2.0.0"

  create_root_management_group       = var.create_root_management_group
  root_management_group_name         = var.root_management_group_name
  root_management_group_display_name = var.root_management_group_display_name
  use_default_alz_structure          = var.use_default_alz_structure
  management_groups                  = var.management_groups
  subscription_associations          = var.subscription_associations
  tags                               = var.tags
}

output "management_group_ids" {
  description = "All management group IDs"
  value       = module.management_groups.management_group_ids
}

output "management_group_details" {
  description = "Detailed management group information"
  value       = module.management_groups.management_group_details
}
```

## Input Variables

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|----------|
| create_root_management_group | Whether to create the root management group | bool | true | no |
| root_management_group_name | Name of the root management group | string | "" | conditional |
| root_management_group_display_name | Display name of the root management group | string | null | no |
| existing_parent_management_group_id | ID of existing parent management group for new children | string | null | no |
| existing_management_group_names | List of existing MG names to reference | list(string) | [] | no |
| management_groups | Custom management groups map | map(object) | {} | no |
| use_default_alz_structure | Use default Azure Landing Zone structure | bool | false | no |
| default_structure_config | Configuration for default structure | object | {...} | no |
| subscription_associations | Subscriptions to associate with management groups | map(object) | {} | no |
| tags | Tags to apply to management groups | map(string) | {} | no |

### management_groups Object Structure

```hcl
management_groups = {
  "mg-name" = {
    display_name = string       # Display name for the MG
    parent_id    = string       # (Optional) ID of external parent MG
    parent_key   = string       # (Optional) Key of internal parent MG
  }
}
```

**Parent Resolution Logic:**
1. If `parent_id` is set → uses that external MG ID
2. Else if `parent_key` is set → looks up the MG created in the same module
3. Else → uses root MG (if created) or `existing_parent_management_group_id`

## Outputs

| Name | Description |
|------|-------------|
| root_management_group_id | ID of the root management group (if created) |
| root_management_group_name | Name of the root management group (if created) |
| management_group_ids | Map of all created management group names to IDs |
| management_group_details | Detailed information about all created MGs |
| subscription_associations | Map of subscription associations |
| existing_management_groups | Map of referenced existing MGs |

## Repository Structure

### Module Repository (This Repo)
```
az-zappsec-tf-mg-module/
├── main.tf           # Main resource definitions
├── variables.tf      # Input variable definitions
├── outputs.tf        # Output definitions
├── versions.tf       # Provider version constraints
├── README.md         # Documentation
└── examples/
    └── complete/     # Complete usage example
```

### Values Repository (Separate Repo)
```
az-zappsec-tf-values/
├── main.tf           # Module invocation
├── variables.tf      # Variable declarations
├── terraform.tfvars  # Variable values
├── outputs.tf        # Output declarations
└── environments/
    ├── dev/
    ├── staging/
    └── prod/
```

## Requirements

- Terraform >= 1.5.0
- Azure Provider >= 3.80.0
- Appropriate Azure permissions to create Management Groups

## Permissions Required

The service principal or user running Terraform must have:
- `Management Group Contributor` role at the tenant root level or appropriate scope
- Permissions to associate subscriptions with management groups

## Best Practices

1. **Version Pinning**: Always pin the module version in production
2. **State Management**: Use remote state (Azure Storage, Terraform Cloud)
3. **Naming Convention**: Use consistent naming for management group keys
4. **Subscription Association**: Carefully plan subscription placement
5. **Testing**: Test in non-production environments first

## Examples

See the [examples](./examples) directory for complete working examples.

## Contributing

Contributions are welcome! Please open an issue or submit a pull request.

## License

MIT License - see LICENSE file for details.

## Support

For issues and questions, please open a GitHub issue in this repository.
