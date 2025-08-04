# AnyPlatform Summary

## What is AnyPlatform?

AnyPlatform is a **YAML-driven code generation framework** that transforms simple declarative configurations into production-ready native applications across multiple platforms. It's designed for solo developers working with AI assistants, allowing them to build complex applications by writing minimal YAML configuration instead of thousands of lines of boilerplate code.

## Core Innovation: Write YAML, Generate Everything

Instead of writing complex React/SwiftUI/Kotlin code, you write simple YAML:

```yaml
# Simple YAML configuration
table:
  name: 'All Users'
  library: 'tanstack'
  variant: 'sortable'
```

This automatically generates:
- React components with ShadcN UI
- Zustand state management stores
- API integrations
- Real-time data synchronization
- Responsive layouts
- And much more...

## Key Architecture Components

### 1. **Modular Package System**
- **14 specialized npm packages** that work together
- Main entry: `@anyplatform/platform` 
- Component packages: `@anyplatform/client.any.components`, `@anyplatform/client.any.data`, etc.
- Each package is independently versioned and auto-published

### 2. **AnyComponent System**
A unified component architecture where everything uses a single `<AnyComponent>` type:
- YAML keys become component types automatically
- No manual imports or prop drilling
- Automatic data store generation and linking
- Built-in override system for customization

### 3. **Calculated Props System**
Three powerful ways to make components dynamic:
- **Simple values**: `show: true`
- **Expressions**: `width: "(completed / total) * 100"`
- **External functions**: Custom JavaScript logic in separate files

### 4. **Convention Over Configuration**
- Component names automatically generate data stores
- File naming conventions eliminate configuration
- Portal-based layout system for precise positioning
- Zero boilerplate architecture

## How It Works

1. **Define your app structure in YAML** (pages, layouts, components)
2. **Run generation command**: `npx anyplatform generate client`
3. **Get production-ready code**: Full React app with routing, state management, UI components
4. **Customize if needed**: Override system allows granular changes
5. **Deploy anywhere**: Generated code is standard React/Node.js

## Target Audience

- **Solo developers** building full-stack applications
- **AI-assisted development** teams (optimized for Claude, GPT, etc.)
- **Rapid prototyping** and MVP development
- **Cross-platform projects** needing consistent architecture

## Key Benefits

### For Developers
- ⚡ **10-100x faster development** - Build apps in hours, not months
- 🎯 **Focus on business logic** - Not boilerplate and setup
- 🔄 **Instant updates** - Change YAML, regenerate, done
- 🧩 **Modular and extensible** - Add custom components easily

### For the Generated Code
- ✨ **Production-ready** - Clean, maintainable, performant
- 📱 **Multi-platform** - React, iOS (SwiftUI), Android (Kotlin)
- 🎨 **Beautiful by default** - ShadcN UI components
- ♿ **Accessible** - WCAG compliant output

## Real-World Example

A complete admin dashboard that would normally take weeks to build can be defined in ~50 lines of YAML:

```yaml
# dashboard.yaml
meta:
  layout: "left-sidebar"
  auth:
    required: true

header:
  name: 'Admin Dashboard'

kanban:
  name: 'Tasks'
  library: 'muji'

table:
  name: 'Users'
  library: 'tanstack'
  variant: 'sortable'

chart:
  name: 'Revenue'
  library: 'recharts'
  type: 'line'
```

This generates a complete dashboard with:
- Authentication and routing
- Responsive sidebar navigation
- Drag-and-drop kanban board
- Sortable/filterable data table
- Interactive charts
- Real-time data synchronization
- State management
- API integration

## Technical Stack

- **Frontend**: React, ShadcN UI, Zustand, TailwindCSS
- **Backend**: Fastify, Supabase, PostgreSQL
- **Mobile**: SwiftUI (iOS), Kotlin Compose (Android)
- **Infrastructure**: Docker, GitHub Actions, npm

## Development Philosophy

1. **YAML-First Development** - Configuration drives everything
2. **Native Code Generation** - Output real, editable code
3. **AI-Native Design** - Built for AI pair programming
4. **Zero Lock-in** - Generated code is yours to modify
5. **Convention Over Configuration** - Smart defaults everywhere

## Current Status & Roadmap

### ✅ Completed
- Core YAML parsing and generation engine
- React + ShadcN component system
- Zustand state management integration
- Calculated props with expressions

### 🔄 In Progress
- Component library expansion
- iOS/Android generators
- Visual YAML editor

### 📋 Planned
- Component marketplace
- Cloud generation service
- Team collaboration features
- More platform targets (Vue, Flutter)

## Bottom Line

AnyPlatform lets you **describe what you want** in simple YAML and automatically generates the complex implementation details. It's like having a senior full-stack developer that instantly turns your ideas into production code - perfect for solo developers who want to build ambitious applications without drowning in boilerplate.