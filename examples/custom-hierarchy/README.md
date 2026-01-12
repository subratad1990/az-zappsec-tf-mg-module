# Custom Hierarchy Example

This example demonstrates creating a fully custom management group hierarchy using the `management_groups` variable with internal parent references.

## Structure Created

```
Zappsec (Root)
├── Platform
│   ├── Security
│   ├── Connectivity
│   ├── Management
│   └── Identity
├── Landing Zone
│   ├── Corp
│   │   ├── Production Corp
│   │   └── Development Corp
│   └── Online
└── Sandbox
```

## Key Features

- Custom hierarchy using `management_groups` map
- Internal parent references using `parent_key`
- Multiple levels of nesting
- Flexible structure

## Usage

```bash
terraform init
terraform plan
terraform apply
```

## Customization

Modify the `management_groups` map to create your desired structure. Use:
- `parent_id = null` and `parent_key = null` for top-level MGs under root
- `parent_key = "parent-mg-name"` to reference another MG in the same map
