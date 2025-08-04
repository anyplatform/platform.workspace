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