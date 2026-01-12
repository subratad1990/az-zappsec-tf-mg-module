# Add to Existing Hierarchy Example

This example demonstrates how to add new management groups to an **existing** management group hierarchy without recreating the entire structure.

## Use Case

You already have a management group hierarchy deployed and want to:
- Add new child management groups to an existing parent
- Extend your hierarchy incrementally
- Maintain separate Terraform state for new additions

## Prerequisites

- An existing management group named `platform` (or modify the data source to match your existing MG)
- Appropriate permissions to create management groups

## Structure Created

This adds three new management groups under the existing `platform` MG:

```
(Existing) Platform
├── (Existing) Security
├── (Existing) Connectivity
├── (Existing) Management
├── (Existing) Identity
├── (New) Cost Management
├── (New) Backup & DR
└── (New) Monitoring
```

## Key Features

- `create_root_management_group = false` - doesn't create a new root
- Uses data source to reference existing parent MG
- `parent_id` references external management group ID
- Separate Terraform state from original deployment

## Usage

1. Update the data source to match your existing MG name
2. Run:
   ```bash
   terraform init
   terraform plan
   terraform apply
   ```

## Notes

- This approach is useful for:
  - Different teams managing different parts of the hierarchy
  - Incremental rollout of new management groups
  - Testing new structures without affecting existing deployments
- Each module invocation can have its own Terraform state
