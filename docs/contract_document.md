# AnyPlatform Package Contracts

This document outlines the contract that each AnyPlatform package must implement to work within the ecosystem.

## Overview

AnyPlatform follows a modular architecture where each package is independently developed, tested, and published to npm. Each package has its own GitHub repository, allowing for independent versioning, development, and deployment. The platform package consumes these component packages dynamically to generate applications from YAML configurations.

The local development environment organizes these repositories:
- `/packages/` directory contains clones of all package repositories
- Root level contains management repositories:
  - `platform.demo` - Complete demo application showcasing all features
  - `platform.examples` - Example projects and code snippets
  - `platform.workspace` - Development tools and workflow scripts

## Package Types

### 1. Orchestrator Package (@anyplatform/platform)

**Purpose**: Main CLI and coordination layer that orchestrates all component packages.

**Responsibilities**:
- Provide CLI interface (`init`, `generate`, `dev`, `build`)
- Parse YAML configurations
- Load and coordinate component generators
- Manage project structure and dependencies
- Handle hot reload development workflow

**Required Exports**:
```typescript
export interface PlatformOrchestrator {
  generateClient(): Promise<void>;
  generateServer(): Promise<void>;
  initProject(): Promise<void>;
  startDevServer(): Promise<void>;
}
```

**Dependencies**: All component packages as npm dependencies
**Entry Point**: `./dist/cli/index.js` (CLI binary)
**Package Structure**:
```
src/
├── cli/           # CLI commands
├── generators/    # Main generation orchestration
├── core/          # YAML parsing and utilities
├── init/          # Project initialization
└── dev/           # Development server
```

### 2. Client Component Packages

**Purpose**: Generate React/ShadcN UI components and related client-side code from YAML configurations.

#### @anyplatform/client.any.components
- **Generates**: React components using ShadcN UI
- **Categories**: layout, singles, repeatables, primitives, advanced
- **Output**: `.tsx` files with TypeScript interfaces

#### @anyplatform/client.any.data  
- **Generates**: Zustand stores with calculated props and API integration
- **Features**: Expression evaluation, external function support, real-time updates
- **Output**: `.ts` store files with auto-generated hooks

#### @anyplatform/client.any.auth
- **Generates**: Authentication flows and components
- **Providers**: Supabase, Auth0, custom JWT
- **Output**: Auth providers, guards, and login components

#### @anyplatform/client.any.api
- **Generates**: API client code with React Query integration
- **Features**: Type-safe API calls, error handling, caching
- **Output**: API hooks and client functions

#### @anyplatform/client.any.obs
- **Generates**: Observability and analytics code
- **Features**: Error tracking, performance monitoring, user analytics
- **Output**: Analytics providers and tracking hooks

**Required Interface for All Client Packages**:
```typescript
export interface ClientComponentGenerator {
  generate(config: ComponentConfig): Promise<GeneratedComponent>;
  getTemplates(): Record<string, HandlebarsTemplate>;
  getSupportedVariants(): string[];
  validateConfig(config: ComponentConfig): ValidationResult;
}

export interface ComponentConfig {
  type: string;
  library?: string;
  variant?: string;
  tokens?: Record<string, string>;
  portal?: string;
  visible?: boolean | ExpressionConfig;
  [key: string]: any;
}

export interface GeneratedComponent {
  files: Array<{
    path: string;
    content: string;
    type: 'tsx' | 'ts' | 'css' | 'json';
  }>;
  dependencies: string[];
  imports: string[];
}
```

### 3. Server Component Packages

**Purpose**: Generate Fastify-based server code and API endpoints from YAML configurations.

#### @anyplatform/server.any.api
- **Generates**: Fastify routes, validation schemas, error handlers
- **Features**: Auto-routing, OpenAPI documentation, middleware
- **Output**: Route handlers and API documentation

#### @anyplatform/server.any.data
- **Generates**: Database models, migrations, queries
- **Providers**: Supabase, PostgreSQL, MongoDB
- **Output**: Database schemas and data access layers

#### @anyplatform/server.any.auth
- **Generates**: Authentication middleware and authorization logic
- **Features**: JWT handling, role-based access, API key management
- **Output**: Auth middleware and security utilities

#### @anyplatform/server.any.services
- **Generates**: Business logic services and domain models
- **Features**: Service layer patterns, dependency injection
- **Output**: Service classes and business logic

#### @anyplatform/server.any.workflows
- **Generates**: Automated workflows and background jobs
- **Features**: Task queues, scheduled jobs, event processing
- **Output**: Workflow definitions and job handlers

#### @anyplatform/server.any.obs
- **Generates**: Server monitoring and logging
- **Features**: Request logging, performance metrics, health checks
- **Output**: Monitoring middleware and dashboards

**Required Interface for All Server Packages**:
```typescript
export interface ServerComponentGenerator {
  generate(config: ServerConfig): Promise<GeneratedServerComponent>;
  getRoutes(): RouteDefinition[];
  getMiddleware(): MiddlewareDefinition[];
  validateConfig(config: ServerConfig): ValidationResult;
}

export interface GeneratedServerComponent {
  files: Array<{
    path: string;
    content: string;
    type: 'ts' | 'js' | 'json' | 'sql';
  }>;
  routes: RouteDefinition[];
  middleware: MiddlewareDefinition[];
  dependencies: string[];
}
```

### 4. Core Packages

#### @anyplatform/client
- **Purpose**: Client-side core functionality and utilities
- **Contains**: Base components, shared utilities, client framework setup
- **Output**: Core client infrastructure

#### @anyplatform/server
- **Purpose**: Server-side core functionality and utilities
- **Contains**: Base server setup, shared middleware, server framework configuration
- **Output**: Core server infrastructure

### 5. Demo and Example Packages (Outside /packages)

#### @anyplatform/platform.demo
- **Purpose**: Complete demo application showcasing all features
- **Location**: `/platform.demo` (outside packages directory)
- **Contains**: Working example with client + server integration
- **Output**: Reference implementation and tutorials

#### @anyplatform/platform.examples
- **Purpose**: Example projects and code snippets
- **Location**: `/platform.examples` (outside packages directory)
- **Contains**: Various use cases and implementation patterns
- **Output**: Learning resources and starter templates

#### @anyplatform/platform.workspace
- **Purpose**: Development tools and workflow scripts
- **Location**: `/platform.workspace` (this repository)
- **Contains**: Setup scripts, testing utilities, documentation tools
- **Output**: Development automation and project management tools

## Package Requirements

### 1. Package.json Standard

```json
{
  "name": "@anyplatform/[package-name]",
  "version": "1.0.0",
  "description": "Package description",
  "main": "dist/index.js",
  "types": "dist/index.d.ts",
  "files": [
    "dist",
    "templates", 
    "generators",
    "component.yaml"
  ],
  "scripts": {
    "build": "tsc && npm run copy-assets",
    "copy-assets": "cp -r src/*/templates dist/ 2>/dev/null || true",
    "test": "jest",
    "test:watch": "jest --watch", 
    "dev": "tsc --watch",
    "lint": "eslint src/**/*.ts",
    "prepublishOnly": "npm run build && npm test"
  },
  "publishConfig": {
    "access": "public"
  },
  "repository": {
    "type": "git",
    "url": "git+https://github.com/anyplatform/[package-name].git"
  },
  "keywords": ["anyplatform", "code-generation", "yaml"],
  "author": "AnyPlatform Team",
  "license": "MIT"
}
```

### 2. Component.yaml Schema

Each component package must include a `component.yaml` file:

```yaml
component:
  name: "package-name"
  version: "1.0.0"
  description: "Package description"
  type: "client-component|server-component|tooling"
  
  targets:
    - web
    - ios      # optional
    - android  # optional
    
  api:
    common_props:
      variant:
        type: string
        description: "Component variant"
        enum: ["default", "custom"]
      tokens:
        type: object
        description: "Design token overrides"
      visible:
        type: [boolean, object]
        description: "Visibility control with expression support"
      portal:
        type: string
        description: "Portal location for rendering"
        
  dependencies: 
    - "@anyplatform/other-package@^1.0.0"
    
  libraries:
    default:
      description: "Default implementation"
      variants: ["default", "simple"]
    shadcn:
      description: "ShadcN UI implementation"
      variants: ["default", "modern", "minimal"]
      
  generated_files:
    - "components/*.tsx"
    - "hooks/*.ts"
    - "types/*.ts"
```

### 3. Directory Structure Standard

```
package-root/
├── src/
│   ├── generators/        # Generator implementations
│   │   ├── index.ts      # Main exports
│   │   ├── base.ts       # Base generator class
│   │   └── [type]/       # Type-specific generators
│   ├── templates/        # Handlebars templates
│   │   ├── [library]/    # Library-specific templates
│   │   └── common/       # Shared templates
│   ├── types/            # TypeScript interfaces
│   │   └── index.ts      # Type exports
│   └── utils/            # Utility functions
├── tests/                # Test files
│   ├── unit/            # Unit tests
│   ├── integration/     # Integration tests
│   └── fixtures/        # Test data
├── docs/                 # Documentation
│   ├── README.md        # Package documentation
│   ├── api.md           # API reference
│   └── examples/        # Usage examples
├── .github/
│   └── workflows/       # CI/CD workflows
├── component.yaml       # Package API definition
├── package.json
├── tsconfig.json
└── jest.config.js
```

### 4. Generator Interface

All generators must implement the base generator interface:

```typescript
export abstract class BaseGenerator {
  abstract generate(config: any): Promise<GeneratedOutput>;
  abstract validate(config: any): ValidationResult;
  abstract getSchema(): JSONSchema;
  
  protected loadTemplate(templateName: string): HandlebarsTemplate {
    // Template loading logic
  }
  
  protected compileTemplate(template: string, data: any): string {
    // Template compilation logic
  }
}

export interface GeneratedOutput {
  files: GeneratedFile[];
  dependencies: string[];
  imports: string[];
  metadata: GenerationMetadata;
}

export interface GeneratedFile {
  path: string;
  content: string;
  type: 'tsx' | 'ts' | 'css' | 'json' | 'js' | 'sql';
  encoding?: 'utf8' | 'binary';
}

export interface ValidationResult {
  valid: boolean;
  errors: ValidationError[];
  warnings: ValidationWarning[];
}
```

### 5. Template System

**Template Organization**:
```
templates/
├── [library]/           # Library-specific templates
│   ├── [variant]/      # Variant-specific templates
│   │   ├── component.tsx.hbs
│   │   ├── types.ts.hbs
│   │   └── styles.css.hbs
│   └── common/         # Shared templates for library
└── base/               # Base templates
```

**Template Requirements**:
- Use Handlebars syntax
- Support partials for reusable code blocks
- Include proper TypeScript types
- Follow platform conventions (React/ShadcN for client, Fastify for server)
- Include error handling and validation

**Template Helpers**:
```typescript
// Custom Handlebars helpers that all packages can use
Handlebars.registerHelper('pascalCase', (str: string) => { /* ... */ });
Handlebars.registerHelper('camelCase', (str: string) => { /* ... */ });
Handlebars.registerHelper('kebabCase', (str: string) => { /* ... */ });
Handlebars.registerHelper('jsonStringify', (obj: any) => { /* ... */ });
```

### 6. Testing Requirements

**Test Structure**:
```typescript
describe('PackageName Generator', () => {
  describe('Configuration Validation', () => {
    it('should validate valid configuration', () => {});
    it('should reject invalid configuration', () => {});
    it('should provide helpful error messages', () => {});
  });

  describe('Code Generation', () => {
    it('should generate valid TypeScript code', () => {});
    it('should handle all supported variants', () => {});
    it('should include proper imports and exports', () => {});
  });

  describe('Template System', () => {
    it('should load templates correctly', () => {});
    it('should compile templates with data', () => {});
    it('should handle missing templates gracefully', () => {});
  });
});
```

**Test Coverage Requirements**:
- Minimum 80% code coverage
- All public API methods tested
- All supported variants tested
- Error handling tested
- Template compilation tested

### 7. Documentation Requirements

**README.md Structure**:
```markdown
# Package Name

Brief description

## Installation
## Usage  
## API Reference
## Examples
## Development
## Contributing
## License
```

**API Documentation**:
- JSDoc comments for all public functions
- Type definitions for all interfaces
- Usage examples for each generator
- Configuration schema documentation

### 8. CI/CD Requirements

**GitHub Actions Workflow**:
```yaml
name: Test and Publish

on:
  push:
    branches: [ main ]
  pull_request:
    branches: [ main ]

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-node@v4
        with:
          node-version: '20'
      - run: npm ci
      - run: npm run lint
      - run: npm test
      - run: npm run build

  publish:
    needs: test
    if: github.ref == 'refs/heads/main'
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-node@v4
        with:
          node-version: '20'
          registry-url: 'https://registry.npmjs.org'
      - run: npm ci
      - run: npm run build
      - name: Publish to npm
        run: npm publish
        env:
          NODE_AUTH_TOKEN: ${{ secrets.NPM_TOKEN }}
```

## Integration Patterns

### 1. Platform Loading

The platform package dynamically loads generators:

```typescript
// Platform package loads component generators
import { ComponentGenerator } from '@anyplatform/client.any.components';

const generator = new ComponentGenerator();
const result = await generator.generate(componentConfig);
```

### 2. YAML to Generator Mapping

```yaml
# YAML configuration
table:
  name: 'User List'
  library: 'tanstack'
  variant: 'sortable'
```

```typescript
// Platform maps YAML to generator
const generator = await import('@anyplatform/client.any.components');
const tableGenerator = generator.getTableGenerator();
const result = await tableGenerator.generate({
  name: 'User List',
  library: 'tanstack', 
  variant: 'sortable'
});
```

### 3. Dependency Management

```typescript
// Generated component includes dependencies
const generatedComponent = await generator.generate(config);

// Platform adds dependencies to package.json
generatedComponent.dependencies.forEach(dep => {
  addDependency(dep);
});
```

## Version Management

### Semantic Versioning

All packages follow semantic versioning:

- **Major** (x.0.0): Breaking changes to API or generated code
- **Minor** (0.x.0): New features, new variants, new libraries
- **Patch** (0.0.x): Bug fixes, template improvements, documentation

### Dependency Updates

The platform package automatically updates to latest compatible versions:

```json
{
  "dependencies": {
    "@anyplatform/client.any.components": "^1.0.0",
    "@anyplatform/client.any.data": "^1.0.0"
  }
}
```

### Breaking Change Protocol

1. Announce breaking change in component package
2. Update component.yaml version (major bump)
3. Provide migration guide in docs
4. Coordinate with platform package team
5. Update platform package to handle new version

## Quality Standards

### Code Generation Quality

- Generated code must be readable and maintainable
- Include proper TypeScript types and interfaces
- Follow platform conventions and best practices
- Include comprehensive error handling
- Support accessibility standards (WCAG 2.1 AA)

### Performance Requirements

- Generation time: < 1 second per component
- Package size: < 5MB per component package
- Template compilation: < 100ms per template
- Memory usage: < 50MB during generation

### Security Standards

- No arbitrary code execution in templates
- Sanitize all user inputs
- Validate all configurations
- Use secure defaults
- Follow OWASP guidelines

## Support Matrix

| Package Type | React | Fastify | SwiftUI | Kotlin | Status |
|-------------|-------|---------|---------|--------|--------|
| platform | ✅ | ✅ | 📋 | 📋 | Active |
| client | ✅ | ❌ | 📋 | 📋 | Active |
| server | ❌ | ✅ | ❌ | ❌ | Active |
| client.any.components | ✅ | ❌ | 📋 | 📋 | Active |
| client.any.data | ✅ | ❌ | 📋 | 📋 | Active |
| client.any.auth | ✅ | ❌ | 📋 | 📋 | Active |
| client.any.api | ✅ | ❌ | 📋 | 📋 | Active |
| client.any.obs | ✅ | ❌ | 📋 | 📋 | Active |
| server.any.api | ❌ | ✅ | ❌ | ❌ | Active |
| server.any.data | ❌ | ✅ | ❌ | ❌ | Active |
| server.any.auth | ❌ | ✅ | ❌ | ❌ | Active |
| server.any.services | ❌ | ✅ | ❌ | ❌ | Active |
| server.any.workflows | ❌ | ✅ | ❌ | ❌ | Active |
| server.any.obs | ❌ | ✅ | ❌ | ❌ | Active |

Legend: ✅ Supported, ❌ Not applicable, 📋 Planned

## Ecosystem Governance

### Package Ownership

- Each package has designated maintainers
- Changes require review from package maintainers
- Breaking changes require ecosystem team approval
- Security updates get priority review and release

### Release Coordination

- Component packages can release independently
- Platform package coordinates major ecosystem releases
- Security patches released immediately
- Feature releases coordinated quarterly

### Community Contributions

- All packages accept community contributions
- Contributors must follow package contracts
- New packages require ecosystem team approval
- Quality standards apply to all contributions

---

This contract ensures all AnyPlatform packages work together seamlessly while maintaining clear boundaries, quality standards, and development independence.