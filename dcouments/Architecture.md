# Module Architecture

## Design Principles

This module is designed with the following principles:

1. **Flexibility First** - Support both default structures and custom hierarchies
2. **Reusability** - Same module for initial deployment and future additions
3. **No Recreation** - Add new MGs without destroying existing ones
4. **Clear Separation** - Module code separate from values/configuration
5. **Parent Flexibility** - Support internal and external parent references

## Core Components

### 1. Variables Layer (`variables.tf`)

**Purpose**: Define all inputs to the module

**Key Variables**:
- `create_root_management_group` - Controls root MG creation
- `use_default_alz_structure` - Enables default Azure Landing Zone structure
- `management_groups` - Flexible map for custom MGs
- `existing_parent_management_group_id` - For extending existing hierarchies

### 2. Data Layer (`data.tf`)

**Purpose**: Reference existing Azure resources

**Usage**: Query existing management groups without managing them

```hcl
data "azurerm_management_group" "existing" {
  for_each = toset(var.existing_management_group_names)
  name     = each.value
}
```

### 3. Logic Layer (`main.tf`)

**Purpose**: Core resource creation and parent resolution

**Key Features**:

#### Local Variables
- Builds default structure if enabled
- Merges default and custom MGs
- Creates MG ID lookup map for parent resolution

#### Parent Resolution Logic
```
Priority Order:
1. parent_id (external/existing MG)
   ↓ (if null)
2. parent_key (internal reference to another MG in same module)
   ↓ (if null)
3. default_parent_id (root MG or existing_parent_management_group_id)
```

#### Resource Creation
- **Root MG**: Conditional creation based on `create_root_management_group`
- **Child MGs**: Created from merged `all_management_groups` local
- **Subscriptions**: Associated with correct MG using lookup

### 4. Output Layer (`outputs.tf`)

**Purpose**: Expose created resources for use in other modules

**Outputs**:
- Individual MG IDs
- Complete MG details (ID, name, display name, parent)
- Subscription associations

## Data Flow

```
User Input (terraform.tfvars)
         ↓
Variable Declarations (variables.tf)
         ↓
Local Processing (main.tf locals block)
   ├─→ Build default structure (if enabled)
   ├─→ Merge with custom MGs
   └─→ Create ID lookup map
         ↓
Parent Resolution
   ├─→ Check parent_id
   ├─→ Check parent_key → lookup in mg_id_map
   └─→ Use default_parent_id
         ↓
Resource Creation
   ├─→ Root MG (conditional)
   ├─→ Management Groups (for_each)
   └─→ Subscription Associations
         ↓
Outputs (outputs.tf)
```

## Use Case Patterns

### Pattern 1: Greenfield with Defaults

```
Input: use_default_alz_structure = true
         ↓
Local: default_level1_groups + default_level2_groups
         ↓
Local: all_management_groups = merge(defaults, custom)
         ↓
Resource: Creates root + all default MGs
         ↓
Output: All MG IDs and details
```

### Pattern 2: Custom Hierarchy

```
Input: management_groups = { platform = {...}, security = {...} }
         ↓
Local: all_management_groups = custom (no defaults)
         ↓
Resolution: platform uses root, security uses platform (via parent_key)
         ↓
Resource: Creates root + custom MGs in correct order
         ↓
Output: Custom MG structure
```

### Pattern 3: Extend Existing

```
Input: create_root_management_group = false
       management_groups = { new-mg = { parent_id = "existing-id" } }
         ↓
Local: default_parent_id = existing_parent_management_group_id
         ↓
Resolution: new-mg uses external parent_id
         ↓
Resource: Creates only new MGs under existing parent
         ↓
Output: New MG IDs
```

## Parent Resolution in Detail

The `parent_management_group_id` attribute is determined by this logic:

```hcl
parent_management_group_id = (
  each.value.parent_id != null ? each.value.parent_id :           # 1. External reference
  each.value.parent_key != null ? local.mg_id_map[each.value.parent_key] : # 2. Internal reference
  local.default_parent_id                                         # 3. Default
)
```

**Example Scenarios**:

1. **External Parent**:
   ```hcl
   new-mg = {
     display_name = "New MG"
     parent_id    = "/providers/Microsoft.Management/managementGroups/existing-mg"
     parent_key   = null
   }
   # Uses: /providers/Microsoft.Management/managementGroups/existing-mg
   ```

2. **Internal Parent**:
   ```hcl
   platform = { display_name = "Platform", parent_id = null, parent_key = null }
   security = { display_name = "Security", parent_id = null, parent_key = "platform" }
   # Security looks up platform's ID from mg_id_map
   ```

3. **Default Parent**:
   ```hcl
   platform = { display_name = "Platform", parent_id = null, parent_key = null }
   # Uses: root MG (if created) or existing_parent_management_group_id
   ```

## Module Invocation Strategies

### Strategy 1: Single Invocation - Complete Hierarchy
Deploy entire hierarchy in one module call. Best for:
- Initial greenfield deployments
- Single team ownership
- Monolithic state management

### Strategy 2: Multiple Invocations - Incremental Growth
Deploy in phases with multiple module calls. Best for:
- Phased rollouts
- Multiple team ownership
- Separate state files per layer

### Strategy 3: Hybrid - Default + Extensions
Start with defaults, add custom MGs later. Best for:
- Quick start with standard structure
- Future customization needs
- Gradual organizational evolution

## Dependency Management

The module uses `depends_on` to ensure correct creation order:

```hcl
resource "azurerm_management_group" "management_groups" {
  # ...
  depends_on = [azurerm_management_group.root]
}
```

This ensures:
1. Root MG created first (if enabled)
2. Child MGs wait for root
3. Subscriptions wait for all MGs

## State Management

### Single State File
All MGs managed in one state file:
- Simple to manage
- Single source of truth
- All changes in one plan/apply

### Multiple State Files
Different MG layers in separate states:
- Isolated blast radius
- Team-based ownership
- Independent deployment cycles

Choose based on organizational structure and risk tolerance.

## Testing Strategy

1. **Default Structure**: Test with `use_default_alz_structure = true`
2. **Custom Hierarchy**: Test with various `management_groups` configurations
3. **Extension**: Test adding to existing MGs
4. **Parent References**: Verify all three parent resolution paths
5. **Subscriptions**: Test association with different MG levels

## Security Considerations

1. **Permissions**: Requires Management Group Contributor role
2. **State Storage**: Store state securely (Azure Storage with encryption)
3. **Subscription IDs**: Consider using variables/secrets for sub IDs
4. **Parent IDs**: Validate external parent MG IDs exist before apply

## Extensibility

The module can be extended with:
- Policy assignments per MG
- Role assignments
- Diagnostic settings
- Custom naming conventions
- Tagging strategies
- Validation rules

Add these as separate resources or sub-modules.
