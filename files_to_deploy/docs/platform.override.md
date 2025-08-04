# AnyPlatform Override System

> Last updated: {{DATE}}
> Maintained in: platform.workspace/files_to_deploy/docs/

## Overview

The AnyPlatform override system allows you to customize generated components without modifying the core generators.

## Override Structure

components/anycomponents/overrides/
├── {type}.{library}.{variant}/
│   ├── Component.tsx          # Base component override
│   ├── styles.css            # Style overrides
│   └── {version}/            # Version-specific overrides
│       └── Component.tsx


## Creating Overrides

1. **Identify the component** you want to override
2. **Create the directory structure** following the naming convention
3. **Copy only the files** you need to modify
4. **Reference the override** in your YAML config:

```yaml
table:
  library: 'tanstack'
  variant: 'sortable'
  override: '2'  # Uses version 2 override
Best Practices

✅ Keep overrides minimal
✅ Document why the override exists
✅ Test with the base component
✅ Version significant changes
❌ Don't override entire components unless necessary
❌ Don't break the component API

Common Override Patterns
Styling Override
tsx// components/anycomponents/overrides/card.shadcn.elevated/styles.css
.card-elevated {
  box-shadow: 0 10px 30px rgba(0, 0, 0, 0.1);
  transition: transform 0.2s;
}

.card-elevated:hover {
  transform: translateY(-2px);
}
Behavior Override
tsx// components/anycomponents/overrides/table.tanstack.sortable/2/TableHeader.tsx
export const TableHeader = ({ columns, onSort }) => {
  // Custom sorting logic
  const handleSort = (column) => {
    // Your custom implementation
  };
  
  return (
    // Your custom header
  );
};

## Convenient Deployment Scripts

**File**: `platform.workspace/scripts/deploy-all.sh`
```bash
#!/bin/bash

# Deploy all standard files to appropriate repositories

echo "🚀 Starting full deployment..."

# Deploy common files to all repos
echo -e "\n📦 Deploying common files..."
./scripts/deploy.sh --all

# Deploy package-specific files
echo -e "\n📦 Deploying package files..."
./scripts/deploy.sh --packages

# Deploy documentation
echo -e "\n📚 Deploying documentation..."
./scripts/deploy.sh --docs

# Deploy TypeScript configs
echo -e "\n⚙️  Deploying TypeScript configurations..."
./scripts/deploy.sh -s config/client/tsconfig.json -d tsconfig.json \
  -r "client,client.any.components,client.any.data,client.any.auth,client.any.api,client.any.obs" \
  -m "chore: update TypeScript config"

./scripts/deploy.sh -s config/server/tsconfig.json -d tsconfig.json \
  -r "server,server.any.api,server.any.data,server.any.auth,server.any.services,server.any.workflows,server.any.obs" \
  -m "chore: update TypeScript config"

echo -e "\n✅ Full deployment complete!"
File: platform.workspace/scripts/quick-deploy.sh
bash#!/bin/bash

# Quick deployment for specific file types

FILE_TYPE=$1

case $FILE_TYPE in
  mcp)
    ./scripts/deploy.sh -s all/.mcp.json -d .mcp.json -m "chore: update MCP config"
    ;;
  prettier)
    ./scripts/deploy.sh -s all/.prettierrc -d .prettierrc -m "chore: update prettier config"
    ;;
  eslint)
    ./scripts/deploy.sh -s all/eslint.config.js -d eslint.config.js -m "chore: update eslint config"
    ;;
  workflow)
    ./scripts/deploy.sh -s packages/.github/workflows/npm-publish.yml -d .github/workflows/npm-publish.yml \
      -e "platform.demo,platform.examples,platform.workspace" -m "ci: update npm workflow"
    ;;
  docs)
    ./scripts/deploy.sh --docs
    ;;
  *)
    echo "Usage: $0 {mcp|prettier|eslint|workflow|docs}"
    exit 1
    ;;
esac