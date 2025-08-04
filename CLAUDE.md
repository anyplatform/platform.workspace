# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Repository Purpose

This is the AnyPlatform Workspace - the control center for the entire AnyPlatform ecosystem. It manages multiple independent GitHub repositories with the following structure:

- **platform.*** repositories (like `platform.demo`, `platform.examples`) are siblings of this workspace
- **All other repositories** (`platform`, `client`, `server`, and their variants) are in the `../packages/` directory
- Each package is its own GitHub repository at `github.com/anyplatform/[package-name]`

## Key Commands

### Build and Development
```bash
npm run build          # TypeScript compilation + copy assets
npm run dev            # Watch mode for TypeScript
npm test               # Run Jest tests
npm run lint           # ESLint on package/**/*.ts
npm run storybook      # Storybook dev server on port 6006
```

### Package Management
```bash
npm run create-package      # Interactive package creator
npm run validate-ecosystem  # Validate all packages against standards
npm run setup-ecosystem     # Full ecosystem setup script
```

### Repository Management Scripts
```bash
# Deploy folders with structure preservation
./scripts/deploy-folder.sh -s "source-folder" -d "dest-folder"
./scripts/deploy-folder.sh -s "scripts" -d "scripts" -r "client,server"

# Delete files from repositories (with automatic backup)
./scripts/delete-from-repos.sh -f "file1.txt,file2.js"
./scripts/delete-from-repos.sh -f "old-script.sh" --dry-run

# Create synchronized commits across all repos
./scripts/workspace-commit-all.sh "update dependencies"

# Deploy specific files to repositories
./scripts/deploy.sh -s SOURCE -d DESTINATION -r "repo1,repo2"
./scripts/deploy.sh --all       # Deploy all common files
./scripts/deploy.sh --packages  # Deploy package-specific files
./scripts/deploy.sh --docs      # Deploy documentation

# Quick deployment shortcuts
./scripts/quick-deploy.sh mcp       # Deploy MCP config
./scripts/quick-deploy.sh prettier  # Deploy prettier config
./scripts/quick-deploy.sh eslint    # Deploy eslint config

# Full ecosystem deployment
./scripts/deploy-all.sh  # Orchestrates complete deployment
```

### Safety Features
All deployment and deletion scripts include:
- Automatic backup commits before operations
- Workspace action tracking (`@anyplatform/workspace action`)
- Dry-run mode for verification
- Atomic operations across all repositories

### Interactive Menu
```bash
npm run menu           # Launch interactive workspace control center
npm run workspace      # Alias for menu
```

## Architecture Overview

### Ecosystem Structure
The workspace manages repositories in two locations:

1. **Packages Directory** (`../packages/`)
   - `platform` - Main CLI and coordination layer
   - `client` - Client-side core functionality  
   - `server` - Server-side core functionality
   - `client.any.*` - Client component packages (components, data, auth, api, obs)
   - `server.any.*` - Server component packages (api, data, auth, services, workflows, obs)
   - `demo` - Demo projects
   - `examples` - Example code

2. **Sibling Repositories** (same level as workspace)
   - `platform.demo` - Complete demo application
   - `platform.examples` - Example projects
   - `platform.yaml2app` - YAML to app generator
   - `platform.yaml2shadcn` - YAML to ShadCN generator
   - `platform.anycomponent` - Component framework
   - `platform.workspace` - This repository

### Uniform Package Structure
Every AnyPlatform package follows identical structure:
- `package/entrypoint.ts` - Standard entrypoint (same across all packages)
- `anyplatform.yaml` - Package contract defining capabilities
- `tests/` - Unit, integration, fixtures
- `storybook/` - Storybook setup (even server packages have it!)
- `docs/` - API documentation and examples

### Package Creation System
The `package_creator_tool.ts` uses Handlebars templates from `templates/package-structure/` to generate new packages with uniform structure. Templates are documented in `scripts/package_templates.txt`.

### Deployment System
Files in `files_to_deploy/` are synchronized across repositories:
- `all/` - Common files for all repos
- `packages/` - Package-specific files
- `docs/` - Documentation files
- `config/client/` and `config/server/` - Type-specific configs

The `deployment-config.yaml` defines deployment rules and targets.

### Contract System
Every package has an `anyplatform.yaml` contract that defines:
- Package metadata and type
- API requests and schemas
- Capabilities and quality standards
- Component specifications (for component packages)

## Working with This Codebase

### Creating New Packages
Use the package creator to maintain uniformity:
```typescript
// From package_creator_tool.ts
createPackage({
  name: 'client.any.forms',
  type: 'client-component',
  description: 'Form component generators',
  githubOrg: 'anyplatform'
})
```

### Deploying Changes
The deployment scripts handle file synchronization across all repositories. Always use these scripts rather than manual copying to ensure consistency and proper git commits.

### Quality Standards
All packages must maintain:
- 80%+ test coverage
- TypeScript strict mode
- ESLint compliance
- Complete Storybook stories
- Uniform structure per package type

## Important Files

### Core Configuration
- `anyplatform.yaml` - This workspace's contract
- `deployment-config.yaml` - Deployment rules and targets
- `templates/package-structure/` - Handlebars templates for packages

### Repository Management Scripts
- `scripts/workspace-commit-all.sh` - Synchronized commits across all repos
- `scripts/deploy-folder.sh` - Deploy folders with structure preservation
- `scripts/delete-from-repos.sh` - Safe file deletion with backups
- `scripts/deploy.sh` - Main deployment script with extensive options
- `scripts/workspace-menu.sh` - Interactive control center for all operations

### Package Creation
- `scripts/package_creator_tool.ts` - Package generation logic
- `scripts/package_templates.txt` - Template documentation

## Utility Scripts

### Claude Code Hook Integration
The workspace has deployed hook scripts to all repositories for Pushover notifications:

- **Location in each repo**: `scripts/claude-hook-wrapper.sh` and `scripts/pushover-notify.sh`
- **Purpose**: Real-time mobile notifications for Claude Code events

To use in any repository:
1. Navigate to the repository
2. Create a `.env` file in the repo's `scripts/` directory:
   ```
   PUSHOVER_USER=your_user_key
   PUSHOVER_API=your_api_token
   ```
3. Configure Claude Code hooks to use: `/path/to/repo/scripts/claude-hook-wrapper.sh`

The wrapper handles:
- **Stop Events**: Task completion notifications
- **UserPromptSubmit**: User input tracking
- **Notification**: Attention required alerts