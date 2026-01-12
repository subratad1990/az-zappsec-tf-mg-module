# Parent Reference Guide

## Understanding How to Attach Management Groups

When creating management groups with this module, you can specify their parent in three ways. This guide explains each approach and when to use it.

---

## Option 1: Default Parent (No Parent Specified)

**When to use:** For top-level management groups that should attach to your root MG.

**How it works:** Don't specify any parent. The MG will automatically attach to:
- The root MG created by this module (if `create_root_management_group = true`)
- OR the `existing_parent_management_group_id` (if provided)

### Example:
```hcl
management_groups = {
  platform = {
    display_name = "Platform"
    # No parent specified = attaches to root
  }
  landing-zone = {
    display_name = "Landing Zone"
    # No parent specified = attaches to root
  }
}
```

**Result:**
```
Root (zappsec)
├── Platform
└── Landing Zone
```

---

## Option 2: Internal Parent Reference (`parent_management_group_name`)

**When to use:** To create parent-child relationships **within the same module** (most common for custom hierarchies).

**How it works:** Use `parent_management_group_name` with the **key name** of another management group defined in the same `management_groups` map.

### Example:
```hcl
management_groups = {
  # Parent MG
  platform = {
    display_name = "Platform"
  }

  # Child MGs - reference the parent by its key name
  security = {
    display_name                 = "Security"
    parent_management_group_name = "platform"  # ← Simple key reference
  }
  connectivity = {
    display_name                 = "Connectivity"
    parent_management_group_name = "platform"  # ← Same parent
  }
}
```

**Result:**
```
Root (zappsec)
└── Platform
    ├── Security
    └── Connectivity
```

### Multi-Level Example:
```hcl
management_groups = {
  landing-zone = {
    display_name = "Landing Zone"
  }
  corp = {
    display_name                 = "Corp"
    parent_management_group_name = "landing-zone"
  }
  prod-corp = {
    display_name                 = "Production Corp"
    parent_management_group_name = "corp"  # ← Corp's child (3 levels deep)
  }
}
```

**Result:**
```
Root (zappsec)
└── Landing Zone
    └── Corp
        └── Production Corp
```

---

## Option 3: External Parent Reference (`parent_management_group_id`)

**When to use:** To attach new MGs to **existing** management groups that are **outside** this module.

**How it works:** Use `parent_management_group_id` with the **full Azure resource ID** of an existing management group.

### Example:
```hcl
# Reference an existing MG
data "azurerm_management_group" "existing_platform" {
  name = "platform"
}

module "new_mgs" {
  source = "..."

  create_root_management_group = false  # Don't create a new root

  management_groups = {
    cost-management = {
      display_name               = "Cost Management"
      parent_management_group_id = data.azurerm_management_group.existing_platform.id
      # ↑ Full Azure resource ID like: /providers/Microsoft.Management/managementGroups/platform
    }
  }
}
```

**Result:** The new "Cost Management" MG is created as a child of the existing "platform" MG.

---

## Comparison Table

| Scenario | Use This | Value Format | Example |
|----------|----------|--------------|---------|
| Attach to root MG | *(nothing)* | N/A | `display_name = "Platform"` |
| Parent is in same module | `parent_management_group_name` | Key name | `parent_management_group_name = "platform"` |
| Parent is external/existing | `parent_management_group_id` | Full Azure ID | `parent_management_group_id = "/providers/Microsoft.Management/..."` |

---

## Common Mistakes to Avoid

### ❌ Wrong: Specifying both parent types
```hcl
security = {
  display_name                 = "Security"
  parent_management_group_id   = "/providers/..."
  parent_management_group_name = "platform"  # ERROR: Can't use both!
}
```
**Validation error:** Each MG can only specify ONE parent reference type.

### ❌ Wrong: Using full ID for internal references
```hcl
platform = {
  display_name = "Platform"
}
security = {
  display_name               = "Security"
  parent_management_group_id = "platform"  # WRONG: Use parent_management_group_name instead
}
```

### ✅ Correct: Use key names for internal references
```hcl
platform = {
  display_name = "Platform"
}
security = {
  display_name                 = "Security"
  parent_management_group_name = "platform"  # Correct!
}
```

---

## Default ALZ Structure

When using `use_default_alz_structure = true`, the module automatically creates this hierarchy:

```
Root (zappsec)
├── Platform
│   ├── Security
│   ├── Connectivity
│   ├── Management
│   └── Identity
├── Landing Zone
│   ├── Online
│   └── Corp
├── Sandbox
└── Decommissioned
```

You can still add custom MGs to this structure:
```hcl
use_default_alz_structure = true

management_groups = {
  custom-app = {
    display_name                 = "Custom Applications"
    parent_management_group_name = "online"  # Attach under the default "online" MG
  }
}
```

---

## Summary

1. **No parent specified** → Attaches to root
2. **`parent_management_group_name`** → Reference another MG in the same module by key name (e.g., `"platform"`)
3. **`parent_management_group_id`** → Reference an existing external MG by full Azure ID

The naming is now self-explanatory:
- `parent_management_group_name` = simple name reference (internal)
- `parent_management_group_id` = full ID reference (external)
