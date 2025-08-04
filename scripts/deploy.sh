#!/bin/bash

# Color codes for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Default values
DRY_RUN=false
COMMIT_CHANGES=true
COMMIT_MESSAGE=""
TARGET_REPOS=()
EXCLUDE_REPOS=()
DEPLOYMENT_ROOT="files_to_deploy"

# Get the workspace root
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WORKSPACE_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
WORKSPACE_ROOT="$(cd "$WORKSPACE_DIR/.." && pwd)"

# Build list of all repositories
ALL_REPOS=()

# Add all packages from packages/ directory
if [[ -d "$WORKSPACE_ROOT/packages" ]]; then
    for dir in "$WORKSPACE_ROOT/packages"/*; do
        if [[ -d "$dir" ]] && [[ -d "$dir/.git" ]]; then
            ALL_REPOS+=("packages/$(basename "$dir")")
        fi
    done
fi

# Add platform.* repos at root level (demo, examples)
for dir in "$WORKSPACE_ROOT"/platform.*; do
    if [[ -d "$dir" ]] && [[ -d "$dir/.git" ]] && [[ "$(basename "$dir")" != "platform.workspace" ]]; then
        ALL_REPOS+=("$(basename "$dir")")
    fi
done

echo "Debug: Found repositories: ${ALL_REPOS[@]}"
echo ""

# Define package repos (everything in packages/)
PACKAGE_REPOS=()
for repo in "${ALL_REPOS[@]}"; do
    if [[ "$repo" == packages/* ]]; then
        PACKAGE_REPOS+=("$repo")
    fi
done

# Function to display usage (keep as before)
usage() {
    cat << EOF
Usage: $0 -s SOURCE -d DESTINATION [OPTIONS]

Deploy files from files_to_deploy directory to repositories.

Required:
  -s, --source SOURCE       Source path within files_to_deploy/
  -d, --dest DESTINATION    Destination path within target repos

Options:
  -r, --repos REPOS         Comma-separated list of specific repos (default: all)
  -e, --exclude REPOS       Comma-separated list of repos to exclude
  -m, --message MESSAGE     Git commit message (default: auto-generated)
  --dry-run                 Show what would be done without making changes
  --no-commit               Copy files but don't commit changes
  -h, --help               Show this help message

Shortcuts:
  --all                     Deploy from files_to_deploy/all/
  --packages                Deploy from files_to_deploy/packages/
  --docs                    Deploy from files_to_deploy/docs/

Examples:
  # Deploy all common files
  ./scripts/deploy.sh --all

  # Deploy specific file to all repos
  ./scripts/deploy.sh -s all/.mcp.json -d .mcp.json

  # Deploy package files to package repos only
  ./scripts/deploy.sh --packages

  # Deploy to specific package
  ./scripts/deploy.sh -s all/.mcp.json -d .mcp.json -r "packages/platform"
EOF
}

# Parse command line arguments (keep as before)
while [[ $# -gt 0 ]]; do
    case $1 in
        -s|--source)
            SOURCE_PATH="$2"
            shift 2
            ;;
        -d|--dest)
            DEST_PATH="$2"
            shift 2
            ;;
        -r|--repos)
            IFS=',' read -ra TARGET_REPOS <<< "$2"
            shift 2
            ;;
        -e|--exclude)
            IFS=',' read -ra EXCLUDE_REPOS <<< "$2"
            shift 2
            ;;
        -m|--message)
            COMMIT_MESSAGE="$2"
            shift 2
            ;;
        --all)
            DEPLOY_ALL=true
            shift
            ;;
        --packages)
            DEPLOY_PACKAGES=true
            shift
            ;;
        --docs)
            DEPLOY_DOCS=true
            shift
            ;;
        --dry-run)
            DRY_RUN=true
            shift
            ;;
        --no-commit)
            COMMIT_CHANGES=false
            shift
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        *)
            echo "Unknown option: $1"
            usage
            exit 1
            ;;
    esac
done

# Function to deploy a single file
deploy_file() {
    local src="$1"
    local dest="$2"
    local repos=("${@:3}")
    
    echo -e "\n${BLUE}📄 Deploying: $src → $dest${NC}"
    
    for repo in "${repos[@]}"; do
        # Construct the full repo path
        if [[ "$repo" == packages/* ]]; then
            REPO_PATH="$WORKSPACE_ROOT/$repo"
        else
            REPO_PATH="$WORKSPACE_ROOT/$repo"
        fi
        
        if [[ ! -d "$REPO_PATH" ]]; then
            echo -e "  ${YELLOW}→ $repo (not found, skipping)${NC}"
            continue
        fi
        
        echo -e "  ${CYAN}→ $repo${NC}"
        
        # Create destination directory if needed
        DEST_DIR=$(dirname "$REPO_PATH/$dest")
        
        if [[ "$DRY_RUN" == true ]]; then
            echo -e "    ${CYAN}[DRY RUN] Would copy to: $REPO_PATH/$dest${NC}"
            continue
        fi
        
        mkdir -p "$DEST_DIR"
        
        # Handle template variables
        if [[ "$src" == *.md ]] || [[ "$src" == *.yml ]] || [[ "$src" == *.yaml ]]; then
            # Process template variables
            sed "s/{{DATE}}/$(date +%Y-%m-%d)/g" "$WORKSPACE_DIR/$DEPLOYMENT_ROOT/$src" > "/tmp/deploy_temp"
            cp "/tmp/deploy_temp" "$REPO_PATH/$dest"
        else
            # Direct copy
            cp -r "$WORKSPACE_DIR/$DEPLOYMENT_ROOT/$src" "$REPO_PATH/$dest"
        fi
        
        if [[ $? -eq 0 ]]; then
            echo -e "    ${GREEN}✅ Copied${NC}"
            
            if [[ "$COMMIT_CHANGES" == true ]]; then
                cd "$REPO_PATH" || exit
                
                if ! git diff --quiet HEAD -- "$dest" 2>/dev/null; then
                    git add "$dest"
                    git commit -m "${COMMIT_MESSAGE:-"chore: update $(basename "$dest") from workspace"}" > /dev/null 2>&1
                    echo -e "    ${GREEN}✅ Committed${NC}"
                fi
                
                cd - > /dev/null
            fi
        fi
    done
}

# Function to deploy directory contents
deploy_directory() {
    local dir="$1"
    local target_repos=("${@:2}")
    
    echo -e "${GREEN}🚀 Deploying $dir/ contents...${NC}"
    
    # Find all files in the directory
    while IFS= read -r -d '' file; do
        # Get relative path from deployment directory
        rel_path="${file#$WORKSPACE_DIR/$DEPLOYMENT_ROOT/$dir/}"
        
        # Skip if it's the directory itself
        if [[ -z "$rel_path" ]] || [[ "$rel_path" == "$dir" ]]; then
            continue
        fi
        
        deploy_file "$dir/$rel_path" "$rel_path" "${target_repos[@]}"
    done < <(find "$WORKSPACE_DIR/$DEPLOYMENT_ROOT/$dir" -type f -print0)
}

# Determine what to deploy
if [[ "$DEPLOY_ALL" == true ]]; then
    deploy_directory "all" "${ALL_REPOS[@]}"
elif [[ "$DEPLOY_PACKAGES" == true ]]; then
    deploy_directory "packages" "${PACKAGE_REPOS[@]}"
elif [[ "$DEPLOY_DOCS" == true ]]; then
    deploy_directory "docs" "${ALL_REPOS[@]}"
elif [[ -n "$SOURCE_PATH" ]] && [[ -n "$DEST_PATH" ]]; then
    # Single file deployment
    if [[ ${#TARGET_REPOS[@]} -eq 0 ]]; then
        TARGET_REPOS=("${ALL_REPOS[@]}")
    fi
    
    # Remove excluded repos
    if [[ ${#EXCLUDE_REPOS[@]} -gt 0 ]]; then
        FILTERED_REPOS=()
        for repo in "${TARGET_REPOS[@]}"; do
            excluded=false
            for exclude in "${EXCLUDE_REPOS[@]}"; do
                if [[ "$repo" == "$exclude" ]]; then
                    excluded=true
                    break
                fi
            done
            if [[ "$excluded" == false ]]; then
                FILTERED_REPOS+=("$repo")
            fi
        done
        TARGET_REPOS=("${FILTERED_REPOS[@]}")
    fi
    
    deploy_file "$SOURCE_PATH" "$DEST_PATH" "${TARGET_REPOS[@]}"
else
    echo -e "${RED}Error: Must specify source and destination, or use a shortcut flag${NC}"
    usage
    exit 1
fi

echo -e "\n${GREEN}✅ Deployment complete!${NC}"