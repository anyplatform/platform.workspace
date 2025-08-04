#!/bin/bash

# AnyPlatform Workspace Interactive Menu
# Easy access to all workspace operations

# Color codes for pretty output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
CYAN='\033[0;36m'
MAGENTA='\033[0;35m'
BOLD='\033[1m'
NC='\033[0m' # No Color

# Get script directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WORKSPACE_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

# Clear screen and show header
show_header() {
    clear
    echo -e "${BOLD}${CYAN}╔══════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${BOLD}${CYAN}║          🚀 AnyPlatform Workspace Control Center 🚀          ║${NC}"
    echo -e "${BOLD}${CYAN}╚══════════════════════════════════════════════════════════════╝${NC}"
    echo ""
}

# Main menu
show_main_menu() {
    echo -e "${BOLD}${GREEN}Main Menu:${NC}"
    echo ""
    echo -e "${BLUE}📦 Deployment Operations${NC}"
    echo "  1) Deploy common files (.mcp.json, prettier, eslint)"
    echo "  2) Deploy specific file to repositories"
    echo "  3) Deploy folder to repositories"
    echo "  4) Delete files from repositories"
    echo "  5) Quick deploy shortcuts"
    echo "  6) Full ecosystem deployment"
    echo ""
    echo -e "${MAGENTA}🔧 Package Management${NC}"
    echo "  7) Create new package"
    echo "  8) Validate ecosystem"
    echo "  9) List all packages"
    echo ""
    echo -e "${YELLOW}🏗️ Development${NC}"
    echo "  10) Build workspace"
    echo "  11) Run tests"
    echo "  12) Start Storybook"
    echo "  13) Lint code"
    echo ""
    echo -e "${CYAN}📚 Information${NC}"
    echo "  14) View deployment configuration"
    echo "  15) View package structure template"
    echo "  16) Show all repositories"
    echo ""
    echo -e "${RED}  0) Exit${NC}"
    echo ""
}

# Deployment submenu
deployment_menu() {
    clear
    show_header
    echo -e "${BOLD}${BLUE}📦 Deployment Operations${NC}"
    echo ""
    echo "  1) Deploy .mcp.json to all repos"
    echo "  2) Deploy .prettierrc to all repos"
    echo "  3) Deploy eslint.config.js to all repos"
    echo "  4) Deploy all common files"
    echo "  5) Deploy package-specific files"
    echo "  6) Deploy documentation"
    echo "  7) Deploy TypeScript configs (client/server)"
    echo "  8) Deploy folder to repositories"
    echo "  9) Delete files from repositories"
    echo "  10) Custom deployment (specify source & destination)"
    echo "  11) Dry run deployment (preview changes)"
    echo ""
    echo "  0) Back to main menu"
    echo ""
    read -p "Select option: " deploy_choice
    
    case $deploy_choice in
        1)
            echo -e "\n${GREEN}Deploying .mcp.json to all repositories...${NC}"
            cd "$WORKSPACE_DIR"
            ./scripts/deploy.sh -s all/.mcp.json -d .mcp.json -m "chore: update MCP configuration"
            read -p "Press Enter to continue..."
            ;;
        2)
            echo -e "\n${GREEN}Deploying .prettierrc to all repositories...${NC}"
            cd "$WORKSPACE_DIR"
            ./scripts/deploy.sh -s all/.prettierrc -d .prettierrc -m "chore: update prettier config"
            read -p "Press Enter to continue..."
            ;;
        3)
            echo -e "\n${GREEN}Deploying eslint.config.js to all repositories...${NC}"
            cd "$WORKSPACE_DIR"
            ./scripts/deploy.sh -s all/eslint.config.js -d eslint.config.js -m "chore: update eslint config"
            read -p "Press Enter to continue..."
            ;;
        4)
            echo -e "\n${GREEN}Deploying all common files...${NC}"
            cd "$WORKSPACE_DIR"
            ./scripts/deploy.sh --all
            read -p "Press Enter to continue..."
            ;;
        5)
            echo -e "\n${GREEN}Deploying package-specific files...${NC}"
            cd "$WORKSPACE_DIR"
            ./scripts/deploy.sh --packages
            read -p "Press Enter to continue..."
            ;;
        6)
            echo -e "\n${GREEN}Deploying documentation...${NC}"
            cd "$WORKSPACE_DIR"
            ./scripts/deploy.sh --docs
            read -p "Press Enter to continue..."
            ;;
        7)
            echo -e "\n${GREEN}Deploying TypeScript configurations...${NC}"
            cd "$WORKSPACE_DIR"
            # Client configs
            ./scripts/deploy.sh -s config/client/tsconfig.json -d tsconfig.json \
                -r "client,client.any.components,client.any.data,client.any.auth,client.any.api,client.any.obs" \
                -m "chore: update TypeScript config"
            # Server configs
            ./scripts/deploy.sh -s config/server/tsconfig.json -d tsconfig.json \
                -r "server,server.any.api,server.any.data,server.any.auth,server.any.services,server.any.workflows,server.any.obs" \
                -m "chore: update TypeScript config"
            read -p "Press Enter to continue..."
            ;;
        8)
            echo -e "\n${GREEN}Deploy folder to repositories...${NC}"
            read -p "Enter source folder path: " source_folder
            read -p "Enter destination folder path (or press Enter for same as source): " dest_folder
            read -p "Enter specific repos (comma-separated) or press Enter for all: " repos
            read -p "Enter additional commit message (optional): " commit_msg
            cd "$WORKSPACE_DIR"
            
            if [ -z "$dest_folder" ]; then
                dest_folder="$source_folder"
            fi
            
            if [ -z "$repos" ]; then
                if [ -z "$commit_msg" ]; then
                    ./scripts/deploy-folder.sh -s "$source_folder" -d "$dest_folder"
                else
                    ./scripts/deploy-folder.sh -s "$source_folder" -d "$dest_folder" -m "$commit_msg"
                fi
            else
                if [ -z "$commit_msg" ]; then
                    ./scripts/deploy-folder.sh -s "$source_folder" -d "$dest_folder" -r "$repos"
                else
                    ./scripts/deploy-folder.sh -s "$source_folder" -d "$dest_folder" -r "$repos" -m "$commit_msg"
                fi
            fi
            read -p "Press Enter to continue..."
            ;;
        9)
            echo -e "\n${RED}Delete files from repositories...${NC}"
            echo -e "${YELLOW}⚠ Warning: This will delete files from repositories!${NC}"
            read -p "Enter files to delete (comma-separated): " files_to_delete
            read -p "Enter specific repos (comma-separated) or press Enter for all: " repos
            read -p "Skip backup commit? (y/N): " skip_backup
            
            cd "$WORKSPACE_DIR"
            
            SKIP_FLAG=""
            if [[ "$skip_backup" =~ ^[Yy]$ ]]; then
                SKIP_FLAG="--skip-backup"
            fi
            
            if [ -z "$repos" ]; then
                ./scripts/delete-from-repos.sh -f "$files_to_delete" $SKIP_FLAG
            else
                ./scripts/delete-from-repos.sh -f "$files_to_delete" -r "$repos" $SKIP_FLAG
            fi
            read -p "Press Enter to continue..."
            ;;
        10)
            echo -e "\n${CYAN}Custom File Deployment${NC}"
            read -p "Source path (within files_to_deploy/): " source
            read -p "Destination path: " dest
            read -p "Target repos (comma-separated, or 'all'): " repos
            read -p "Commit message: " message
            
            if [[ "$repos" == "all" ]]; then
                repos_arg=""
            else
                repos_arg="-r \"$repos\""
            fi
            
            echo -e "\n${GREEN}Deploying $source to $dest...${NC}"
            cd "$WORKSPACE_DIR"
            eval "./scripts/deploy.sh -s \"$source\" -d \"$dest\" $repos_arg -m \"$message\""
            read -p "Press Enter to continue..."
            ;;
        11)
            echo -e "\n${YELLOW}Dry Run Mode - Preview Only${NC}"
            read -p "What would you like to preview? (all/packages/docs): " preview_type
            cd "$WORKSPACE_DIR"
            ./scripts/deploy.sh --$preview_type --dry-run
            read -p "Press Enter to continue..."
            ;;
        0)
            return
            ;;
    esac
}

# Quick deploy menu
quick_deploy_menu() {
    clear
    show_header
    echo -e "${BOLD}${BLUE}⚡ Quick Deploy Shortcuts${NC}"
    echo ""
    echo "  1) MCP configuration"
    echo "  2) Prettier configuration"
    echo "  3) ESLint configuration"
    echo "  4) GitHub workflow"
    echo "  5) Documentation"
    echo ""
    echo "  0) Back to main menu"
    echo ""
    read -p "Select option: " quick_choice
    
    case $quick_choice in
        1)
            echo -e "\n${GREEN}Quick deploying MCP config...${NC}"
            cd "$WORKSPACE_DIR"
            ./scripts/quick-deploy.sh mcp
            read -p "Press Enter to continue..."
            ;;
        2)
            echo -e "\n${GREEN}Quick deploying Prettier config...${NC}"
            cd "$WORKSPACE_DIR"
            ./scripts/quick-deploy.sh prettier
            read -p "Press Enter to continue..."
            ;;
        3)
            echo -e "\n${GREEN}Quick deploying ESLint config...${NC}"
            cd "$WORKSPACE_DIR"
            ./scripts/quick-deploy.sh eslint
            read -p "Press Enter to continue..."
            ;;
        4)
            echo -e "\n${GREEN}Quick deploying GitHub workflow...${NC}"
            cd "$WORKSPACE_DIR"
            ./scripts/quick-deploy.sh workflow
            read -p "Press Enter to continue..."
            ;;
        5)
            echo -e "\n${GREEN}Quick deploying documentation...${NC}"
            cd "$WORKSPACE_DIR"
            ./scripts/quick-deploy.sh docs
            read -p "Press Enter to continue..."
            ;;
        0)
            return
            ;;
    esac
}

# Package creation wizard
create_package_wizard() {
    clear
    show_header
    echo -e "${BOLD}${MAGENTA}🔧 Create New Package${NC}"
    echo ""
    echo "Package types:"
    echo "  - orchestrator: Main CLI and coordination"
    echo "  - client-component: Client-side component generators"
    echo "  - server-component: Server-side component generators"
    echo "  - tooling: Development tools"
    echo "  - example: Example applications"
    echo ""
    
    read -p "Package name (e.g., client.any.forms): " pkg_name
    read -p "Package type: " pkg_type
    read -p "Description: " pkg_desc
    read -p "GitHub org (default: anyplatform): " github_org
    
    github_org=${github_org:-anyplatform}
    
    echo -e "\n${GREEN}Creating package $pkg_name...${NC}"
    cd "$WORKSPACE_DIR"
    
    # TODO: Call the TypeScript package creator
    echo "npm run create-package -- --name \"$pkg_name\" --type \"$pkg_type\" --description \"$pkg_desc\" --github-org \"$github_org\""
    
    read -p "Press Enter to continue..."
}

# List all packages
list_packages() {
    clear
    show_header
    echo -e "${BOLD}${CYAN}📦 All Managed Packages${NC}"
    echo ""
    
    echo -e "${GREEN}Core Packages:${NC}"
    echo "  • platform - Main CLI and coordination layer"
    echo "  • client - Client-side core functionality"
    echo "  • server - Server-side core functionality"
    echo ""
    
    echo -e "${BLUE}Client Component Packages:${NC}"
    echo "  • client.any.components - React/ShadcN UI generators"
    echo "  • client.any.data - Zustand stores with API integration"
    echo "  • client.any.auth - Authentication flows"
    echo "  • client.any.api - API client with React Query"
    echo "  • client.any.obs - Observability and analytics"
    echo ""
    
    echo -e "${MAGENTA}Server Component Packages:${NC}"
    echo "  • server.any.api - Fastify routes and endpoints"
    echo "  • server.any.data - Database models and queries"
    echo "  • server.any.auth - Authentication middleware"
    echo "  • server.any.services - Business logic services"
    echo "  • server.any.workflows - Background jobs"
    echo "  • server.any.obs - Server monitoring"
    echo ""
    
    echo -e "${YELLOW}Management Repositories:${NC}"
    echo "  • platform.demo - Complete demo application"
    echo "  • platform.examples - Example projects"
    echo "  • platform.workspace - This workspace"
    echo ""
    
    read -p "Press Enter to continue..."
}

# Show deployment config
show_deployment_config() {
    clear
    show_header
    echo -e "${BOLD}${CYAN}📋 Deployment Configuration${NC}"
    echo ""
    
    if [[ -f "$WORKSPACE_DIR/deployment-config.yaml" ]]; then
        cat "$WORKSPACE_DIR/deployment-config.yaml" | head -40
        echo ""
        echo "... (showing first 40 lines)"
    else
        echo "deployment-config.yaml not found"
    fi
    
    echo ""
    read -p "Press Enter to continue..."
}

# Show all repositories
show_repositories() {
    clear
    show_header
    echo -e "${BOLD}${CYAN}📂 Repository Status${NC}"
    echo ""
    
    WORKSPACE_ROOT="$(cd "$WORKSPACE_DIR/.." && pwd)"
    
    echo -e "${GREEN}Packages in /packages/:${NC}"
    if [[ -d "$WORKSPACE_ROOT/packages" ]]; then
        for dir in "$WORKSPACE_ROOT/packages"/*; do
            if [[ -d "$dir" ]] && [[ -d "$dir/.git" ]]; then
                repo_name=$(basename "$dir")
                cd "$dir"
                branch=$(git branch --show-current 2>/dev/null || echo "unknown")
                status=$(git status --porcelain 2>/dev/null | wc -l | xargs)
                if [[ "$status" -eq 0 ]]; then
                    status_text="${GREEN}clean${NC}"
                else
                    status_text="${YELLOW}$status changes${NC}"
                fi
                echo -e "  • $repo_name [$branch] - $status_text"
            fi
        done
    else
        echo "  No packages directory found"
    fi
    
    echo ""
    echo -e "${BLUE}Platform repos at root:${NC}"
    for dir in "$WORKSPACE_ROOT"/platform.*; do
        if [[ -d "$dir" ]] && [[ -d "$dir/.git" ]]; then
            repo_name=$(basename "$dir")
            cd "$dir"
            branch=$(git branch --show-current 2>/dev/null || echo "unknown")
            status=$(git status --porcelain 2>/dev/null | wc -l | xargs)
            if [[ "$status" -eq 0 ]]; then
                status_text="${GREEN}clean${NC}"
            else
                status_text="${YELLOW}$status changes${NC}"
            fi
            echo -e "  • $repo_name [$branch] - $status_text"
        fi
    done
    
    cd "$WORKSPACE_DIR"
    echo ""
    read -p "Press Enter to continue..."
}

# Main loop
main() {
    while true; do
        show_header
        show_main_menu
        read -p "Select option: " choice
        
        case $choice in
            1)
                deployment_menu
                ;;
            2)
                deployment_menu
                ;;
            3)
                deployment_menu
                ;;
            4)
                deployment_menu
                ;;
            5)
                quick_deploy_menu
                ;;
            6)
                echo -e "\n${GREEN}Running full ecosystem deployment...${NC}"
                cd "$WORKSPACE_DIR"
                ./scripts/deploy-all.sh
                read -p "Press Enter to continue..."
                ;;
            7)
                create_package_wizard
                ;;
            8)
                echo -e "\n${GREEN}Validating ecosystem...${NC}"
                cd "$WORKSPACE_DIR"
                npm run validate-ecosystem
                read -p "Press Enter to continue..."
                ;;
            9)
                list_packages
                ;;
            10)
                echo -e "\n${GREEN}Building workspace...${NC}"
                cd "$WORKSPACE_DIR"
                npm run build
                read -p "Press Enter to continue..."
                ;;
            11)
                echo -e "\n${GREEN}Running tests...${NC}"
                cd "$WORKSPACE_DIR"
                npm test
                read -p "Press Enter to continue..."
                ;;
            12)
                echo -e "\n${GREEN}Starting Storybook...${NC}"
                echo "Storybook will open at http://localhost:6006"
                cd "$WORKSPACE_DIR"
                npm run storybook
                ;;
            13)
                echo -e "\n${GREEN}Running linter...${NC}"
                cd "$WORKSPACE_DIR"
                npm run lint
                read -p "Press Enter to continue..."
                ;;
            14)
                show_deployment_config
                ;;
            15)
                echo -e "\n${CYAN}Opening package templates documentation...${NC}"
                cd "$WORKSPACE_DIR"
                less scripts/package_templates.txt
                ;;
            16)
                show_repositories
                ;;
            0)
                echo -e "\n${GREEN}Goodbye!${NC}"
                exit 0
                ;;
            *)
                echo -e "\n${RED}Invalid option${NC}"
                sleep 1
                ;;
        esac
    done
}

# Start the application
main