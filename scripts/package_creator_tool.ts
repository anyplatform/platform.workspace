// AnyPlatform Workspace - Package Creator
// Creates new packages with uniform structure using templates

import * as fs from 'fs/promises';
import * as path from 'path';
import Handlebars from 'handlebars';
import { execSync } from 'child_process';

export interface CreatePackageOptions {
  name: string;
  type: 'orchestrator' | 'client-component' | 'server-component' | 'tooling' | 'example';
  description?: string;
  githubOrg?: string;
  baseDir?: string;
  createRepo?: boolean;
  githubToken?: string;
}

export interface PackageTemplate {
  name: string;
  type: string;
  description: string;
  githubOrg: string;
  npmScope: string;
  dependencies: Record<string, string>;
  devDependencies: Record<string, string>;
  capabilities: string[];
  hasComponents: boolean;
  hasStorybook: boolean;
  hasServer: boolean;
}

export class PackageCreator {
  private templatesDir: string;
  
  constructor(templatesDir?: string) {
    this.templatesDir = templatesDir || path.join(__dirname, '../../templates');
  }

  async createPackage(options: CreatePackageOptions): Promise<void> {
    console.log(`🎯 Creating package: ${options.name} (${options.type})`);
    
    // Prepare template data
    const templateData = this.prepareTemplateData(options);
    
    // Create package directory
    const packagePath = path.join(options.baseDir || '.', options.name);
    await this.createDirectoryStructure(packagePath);
    
    // Generate files from templates
    await this.generateFromTemplates(templateData, packagePath);
    
    // Initialize git
    await this.initializeGit(packagePath, options);
    
    console.log(`✅ Package ${options.name} created successfully!`);
  }

  private prepareTemplateData(options: CreatePackageOptions): PackageTemplate {
    const githubOrg = options.githubOrg || 'anyplatform';
    
    return {
      name: options.name,
      type: options.type,
      description: options.description || `AnyPlatform ${options.type} package`,
      githubOrg,
      npmScope: `@${githubOrg}`,
      dependencies: this.getDependencies(options.type),
      devDependencies: this.getDevDependencies(),
      capabilities: this.getCapabilities(options.type),
      hasComponents: options.type.includes('component'),
      hasStorybook: true, // All packages get Storybook!
      hasServer: options.type === 'server-component'
    };
  }

  private async createDirectoryStructure(packagePath: string): Promise<void> {
    // Standard structure - IDENTICAL for all packages
    const directories = [
      'package/generators',
      'package/templates',
      'package/types',
      'package/utils',
      'tests/unit',
      'tests/integration', 
      'tests/fixtures',
      'storybook/stories',
      'storybook/.storybook',
      'docs/examples'
    ];

    await fs.mkdir(packagePath, { recursive: true });
    
    for (const dir of directories) {
      await fs.mkdir(path.join(packagePath, dir), { recursive: true });
    }
  }

  private async generateFromTemplates(data: PackageTemplate, packagePath: string): Promise<void> {
    const templates = [
      { template: 'package.json.hbs', output: 'package.json' },
      { template: 'anyplatform.yaml.hbs', output: 'anyplatform.yaml' },
      { template: 'README.md.hbs', output: 'README.md' },
      { template: 'tsconfig.json.hbs', output: 'tsconfig.json' },
      { template: 'entrypoint.ts.hbs', output: 'package/entrypoint.ts' },
      { template: 'basic.test.ts.hbs', output: 'tests/unit/basic.test.ts' },
      { template: 'storybook-main.js.hbs', output: 'storybook/.storybook/main.js' },
      { template: 'example.stories.ts.hbs', output: 'storybook/stories/Example.stories.ts' },
      { template: 'api.md.hbs', output: 'docs/api.md' },
      { template: '.gitignore.hbs', output: '.gitignore' }
    ];

    for (const { template, output } of templates) {
      await this.generateFile(template, output, data, packagePath);
    }

    // Generate type-specific files
    await this.generateTypeSpecificFiles(data, packagePath);
  }

  private async generateFile(templateName: string, outputPath: string, data: PackageTemplate, packagePath: string): Promise<void> {
    try {
      const templatePath = path.join(this.templatesDir, 'package-structure', templateName);
      const templateContent = await fs.readFile(templatePath, 'utf-8');
      
      const template = Handlebars.compile(templateContent);
      const result = template(data);
      
      const fullOutputPath = path.join(packagePath, outputPath);
      await fs.writeFile(fullOutputPath, result);
      
      console.log(`   ✅ Generated ${outputPath}`);
    } catch (error) {
      console.error(`   ❌ Failed to generate ${outputPath}:`, error);
    }
  }

  private async generateTypeSpecificFiles(data: PackageTemplate, packagePath: string): Promise<void> {
    switch (data.type) {
      case 'client-component':
        await this.generateClientComponentFiles(data, packagePath);
        break;
      case 'server-component':
        await this.generateServerComponentFiles(data, packagePath);
        break;
      case 'orchestrator':
        await this.generateOrchestratorFiles(data, packagePath);
        break;
      case 'tooling':
        await this.generateToolingFiles(data, packagePath);
        break;
      case 'example':
        await this.generateExampleFiles(data, packagePath);
        break;
    }
  }

  private async generateClientComponentFiles(data: PackageTemplate, packagePath: string): Promise<void> {
    // Client-specific generator files
    const clientFiles = [
      { template: 'client-generator.ts.hbs', output: 'package/generators/index.ts' },
      { template: 'component-types.ts.hbs', output: 'package/types/index.ts' },
      { template: 'react-template.tsx.hbs', output: 'package/templates/component.tsx.hbs' }
    ];

    for (const { template, output } of clientFiles) {
      await this.generateFile(template, output, data, packagePath);
    }
  }

  private async generateServerComponentFiles(data: PackageTemplate, packagePath: string): Promise<void> {
    // Server-specific generator files
    const serverFiles = [
      { template: 'server-generator.ts.hbs', output: 'package/generators/index.ts' },
      { template: 'server-types.ts.hbs', output: 'package/types/index.ts' },
      { template: 'fastify-template.ts.hbs', output: 'package/templates/route.ts.hbs' }
    ];

    for (const { template, output } of serverFiles) {
      await this.generateFile(template, output, data, packagePath);
    }

    // Special Storybook setup for server packages
    await this.generateServerStorybook(data, packagePath);
  }

  private async generateServerStorybook(data: PackageTemplate, packagePath: string): Promise<void> {
    // Server packages get special Storybook that spins up Fastify
    const serverStorybookContent = `
export default {
  title: 'Server/API Testing',
};

export const FastifyServer = () => {
  return \`
    <div style="padding: 1rem; border: 1px solid #ccc; border-radius: 4px;">
      <h3>🚀 Fastify Server Testing</h3>
      <p><strong>Server Status:</strong> <span id="status">Starting...</span></p>
      <div style="margin: 1rem 0;">
        <button onclick="startServer()" style="margin-right: 0.5rem;">Start Server</button>
        <button onclick="stopServer()" style="margin-right: 0.5rem;">Stop Server</button>
        <button onclick="testEndpoint()">Test Endpoint</button>
      </div>
      <div>
        <h4>Response:</h4>
        <pre id="response" style="background: #f5f5f5; padding: 1rem; border-radius: 4px;">No response yet...</pre>
      </div>
    </div>
    <script>
      let server = null;
      
      async function startServer() {
        document.getElementById('status').textContent = 'Starting...';
        // In real implementation, this would start the Fastify server
        setTimeout(() => {
          document.getElementById('status').textContent = 'Running on :3001';
          document.getElementById('status').style.color = 'green';
        }, 1000);
      }
      
      async function stopServer() {
        document.getElementById('status').textContent = 'Stopped';
        document.getElementById('status').style.color = 'red';
      }
      
      async function testEndpoint() {
        document.getElementById('response').textContent = 'Testing endpoint...';
        // In real implementation, this would call the actual endpoint
        setTimeout(() => {
          document.getElementById('response').textContent = JSON.stringify({
            status: 'success',
            data: { message: 'Hello from ${data.name}!' },
            timestamp: new Date().toISOString()
          }, null, 2);
        }, 500);
      }
      
      // Auto-start server when story loads
      startServer();
    </script>
  \`;
};
`;

    await fs.writeFile(
      path.join(packagePath, 'storybook/stories/Server.stories.ts'),
      serverStorybookContent
    );
  }

  private async generateOrchestratorFiles(data: PackageTemplate, packagePath: string): Promise<void> {
    // CLI files for orchestrator
    const orchestratorFiles = [
      { template: 'cli.ts.hbs', output: 'package/cli/index.ts' },
      { template: 'orchestrator-generator.ts.hbs', output: 'package/generators/index.ts' }
    ];

    for (const { template, output } of orchestratorFiles) {
      await this.generateFile(template, output, data, packagePath);
    }
  }

  private async generateToolingFiles(data: PackageTemplate, packagePath: string): Promise<void> {
    // Utility files for tooling packages
    const toolingFiles = [
      { template: 'tooling-utils.ts.hbs', output: 'package/utils/index.ts' }
    ];

    for (const { template, output } of toolingFiles) {
      await this.generateFile(template, output, data, packagePath);
    }
  }

  private async generateExampleFiles(data: PackageTemplate, packagePath: string): Promise<void> {
    // Example project files
    await fs.mkdir(path.join(packagePath, 'yaml/client'), { recursive: true });
    await fs.mkdir(path.join(packagePath, 'generated'), { recursive: true });
    
    // Create example YAML files
    const exampleYaml = `
# Example AnyPlatform configuration
meta:
  name: "${data.name} Example"
  
card:
  name: "Example Card"
  library: "shadcn"
  variant: "default"
`;

    await fs.writeFile(
      path.join(packagePath, 'yaml/client/example.yaml'),
      exampleYaml
    );
  }

  private async initializeGit(packagePath: string, options: CreatePackageOptions): Promise<void> {
    try {
      execSync('git init', { cwd: packagePath, stdio: 'pipe' });
      execSync(`git remote add origin https://github.com/${options.githubOrg || 'anyplatform'}/${options.name}.git`, 
               { cwd: packagePath, stdio: 'pipe' });
      
      console.log(`   ✅ Git initialized for ${options.name}`);
    } catch (error) {
      console.log(`   ⚠️  Git initialization failed for ${options.name}`);
    }
  }

  private getDependencies(type: string): Record<string, string> {
    const common = {
      '@types/node': '^20.8.0'
    };

    switch (type) {
      case 'orchestrator':
        return { ...common, commander: '^11.1.0', yaml: '^2.3.4', handlebars: '^4.7.8' };
      case 'client-component':
      case 'server-component':
        return { ...common, handlebars: '^4.7.8', yaml: '^2.3.4' };
      case 'tooling':
        return { ...common, commander: '^11.1.0', inquirer: '^9.2.0' };
      default:
        return common;
    }
  }

  private getDevDependencies(): Record<string, string> {
    return {
      typescript: '^5.2.2',
      jest: '^29.7.0',
      '@types/jest': '^29.5.0',
      eslint: '^8.50.0',
      '@typescript-eslint/eslint-plugin': '^6.7.0',
      '@typescript-eslint/parser': '^6.7.0',
      '@storybook/html': '^7.5.0',
      '@storybook/html-vite': '^7.5.0'
    };
  }

  private getCapabilities(type: string): string[] {
    switch (type) {
      case 'client-component':
      case 'server-component':
        return ['generate_code', 'validate_config', 'provide_schema'];
      case 'orchestrator':
        return ['project_init', 'code_generation', 'dev_server'];
      case 'tooling':
        return ['ecosystem_management', 'quality_control'];
      default:
        return ['package_info'];
    }
  }
}

// CLI interface
export async function createPackage(options: CreatePackageOptions): Promise<void> {
  const creator = new PackageCreator();
  await creator.createPackage(options);
}
