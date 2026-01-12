# Complete Management Group Example

This example demonstrates a complete implementation of the Azure Management Groups module with all features.

## Structure Created

```
Zappsec (Root)
├── Platform
│   ├── Security
│   ├── Connectivity
│   ├── Identity
│   └── Management
├── Landing Zone
│   ├── Corp
│   │   ├── Production Corp
│   │   └── Development Corp
│   └── Online
├── Decommissioned
└── Sandbox
```

## Usage

1. Update the subscription IDs in `main.tf` to match your Azure subscriptions
2. Ensure you have appropriate Azure credentials configured
3. Initialize Terraform:
   ```bash
   terraform init
   ```
4. Review the plan:
   ```bash
   terraform plan
   ```
5. Apply the configuration:
   ```bash
   terraform apply
   ```

## What This Example Includes

- Root management group (Zappsec)
- 4 Level 1 management groups
- 6 Level 2 management groups
- 2 Level 3 management groups (demonstrating deeper hierarchy)
- 6 subscription associations
- Tags applied to all resources

## Customization

Modify the `main.tf` file to adjust:
- Management group names and display names
- Hierarchy structure
- Subscription associations
- Tags

## Clean Up

To destroy all resources:
```bash
terraform destroy
```

**Note**: Ensure no subscriptions are associated with management groups before destroying, or handle them appropriately in your destroy plan.
