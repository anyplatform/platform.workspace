#!/bin/bash

# Deploy a folder and its contents to AnyPlatform repositories
# Usage: ./deploy-folder.sh -s "source-folder" [-d "dest-folder"] [-r "repo1,repo2"] [-m "commit message"]

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Default values
SOURCE=""
DESTINATION=""
REPOS=""
MESSAGE=""
DRY_RUN=false
SKIP_BACKUP=false

# Function to print usage
usage() {
    echo "Usage: $0 -s \"source-folder\" [-d \"dest-folder\"] [-r \"repo1,repo2\"] [-m \"commit message\"] [--dry-run]"
    echo ""
    echo "Options:"
    echo "  -s, --source     Source folder path (required)"
    echo "  -d, --dest       Destination folder path (default: same as source)"
    echo "  -r, --repos      Comma-separated list of specific repos (default: all)"
    echo "  -m, --message    Additional commit message (optional)"
    echo "  --dry-run        Show what would be deployed without making changes"
    echo "  --skip-backup    Skip the safety backup commit (not recommended)"
    echo "  -h, --help       Show this help message"
    echo ""
    echo "Examples:"
    echo "  $0 -s \"scripts\" -d \"scripts\""
    echo "  $0 -s \"files_to_deploy/scripts\" -d \"scripts\""
    echo "  $0 -s \"templates/hooks\" -d \"hooks\" -r \"platform.demo,platform.examples\""
    echo ""
    echo "Note: Creates the destination folder if it doesn't exist"
    exit 1
}

# Parse arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        -s|--source)
            SOURCE="$2"
            shift 2
            ;;
        -d|--dest)
            DESTINATION="$2"
            shift 2
            ;;
        -r|--repos)
            REPOS="$2"
            shift 2
            ;;
        -m|--message)
            MESSAGE="$2"
            shift 2
            ;;
        --dry-run)
            DRY_RUN=true
            shift
            ;;
        --skip-backup)
            SKIP_BACKUP=true
            shift
            ;;
        -h|--help)
            usage
            ;;
        *)
            echo "Unknown option: $1"
            usage
            ;;
    esac
done

# Check required arguments
if [ -z "$SOURCE" ]; then
    echo -e "${RED}❌ Error: Source folder must be specified with -s${NC}"
    usage
fi

# Use source as destination if not specified
if [ -z "$DESTINATION" ]; then
    DESTINATION="$SOURCE"
fi

# Get repository root
WORKSPACE_ROOT=$(dirname "$(dirname "$(realpath "$0")")")
cd "$WORKSPACE_ROOT"

# Check if source folder exists
if [ ! -d "$SOURCE" ]; then
    echo -e "${RED}❌ Error: Source folder '$SOURCE' does not exist${NC}"
    exit 1
fi

# Create backup commit first (unless skipped or dry-run)
if [ "$DRY_RUN" = false ] && [ "$SKIP_BACKUP" = false ]; then
    echo -e "${BLUE}🔒 Creating backup commit in all repositories...${NC}"
    echo ""
    
    # Run workspace commit script
    if ! ./scripts/workspace-commit-all.sh "pre-deploy backup - preparing to deploy folder: $SOURCE -> $DESTINATION"; then
        echo -e "${RED}❌ Failed to create backup commits${NC}"
        echo -e "Aborting deployment for safety. Use --skip-backup to bypass (not recommended)."
        exit 1
    fi
    
    echo ""
    echo -e "${GREEN}✅ Backup commits created successfully${NC}"
    echo ""
fi

# Find all repositories
if [ -z "$REPOS" ]; then
    # Find all directories that are git repositories (excluding workspace itself)
    # platform.* repos are siblings, everything else is in packages/
    REPO_LIST=""
    
    # Find platform.* repos in parent directory (siblings of platform.workspace)
    if [ -d ".." ]; then
        PLATFORM_REPOS=$(find .. -maxdepth 1 -type d -name "platform.*" 2>/dev/null | grep -v platform.workspace || true)
        REPO_LIST="$REPO_LIST $PLATFORM_REPOS"
    fi
    
    # Find ALL repos in packages directory (including platform, client, server, etc.)
    if [ -d "../packages" ]; then
        PACKAGE_REPOS=$(find ../packages -maxdepth 1 -type d -not -name "packages" -not -name ".*" 2>/dev/null || true)
        REPO_LIST="$REPO_LIST $PACKAGE_REPOS"
    fi
    
    REPO_LIST=$(echo $REPO_LIST | tr ' ' '\n' | sort -u | tr '\n' ' ')
else
    # Use specified repositories
    IFS=',' read -ra REPO_ARRAY <<< "$REPOS"
    REPO_LIST=""
    for repo in "${REPO_ARRAY[@]}"; do
        repo=$(echo "$repo" | xargs) # Trim whitespace
        # Check if it's a platform.* repo (sibling)
        if [[ "$repo" == platform.* ]] && [ -d "../$repo" ]; then
            REPO_LIST="$REPO_LIST ../$repo"
        # Otherwise check in packages directory
        elif [ -d "../packages/$repo" ]; then
            REPO_LIST="$REPO_LIST ../packages/$repo"
        else
            echo -e "${YELLOW}⚠ Warning: Repository $repo not found, skipping${NC}"
        fi
    done
fi

if [ -z "$REPO_LIST" ]; then
    echo -e "${RED}❌ No repositories found${NC}"
    exit 1
fi

echo -e "${BLUE}📁 Deploying folder: $SOURCE → $DESTINATION${NC}"
if [ "$DRY_RUN" = true ]; then
    echo -e "${YELLOW}DRY RUN MODE - No changes will be made${NC}"
fi
echo ""

# Track statistics
TOTAL_FILES=0
REPOS_DEPLOYED=0

# Count files in source folder
FILE_COUNT=$(find "$SOURCE" -type f | wc -l | xargs)
echo -e "${CYAN}Found $FILE_COUNT files to deploy${NC}"
echo ""

# Process each repository
for repo_path in $REPO_LIST; do
    repo_name=$(basename "$repo_path")
    echo -e "${CYAN}→ $repo_name${NC}"
    
    DEST_PATH="$repo_path/$DESTINATION"
    
    if [ "$DRY_RUN" = true ]; then
        echo -e "  ${BLUE}Would create folder: $DESTINATION${NC}"
        echo -e "  ${BLUE}Would copy $FILE_COUNT files${NC}"
    else
        # Create destination folder if it doesn't exist
        mkdir -p "$DEST_PATH"
        
        # Copy all contents from source to destination
        cp -r "$SOURCE"/* "$DEST_PATH/" 2>/dev/null || {
            # If source folder is empty or copy fails
            if [ $FILE_COUNT -eq 0 ]; then
                echo -e "  ${YELLOW}⚠ Source folder is empty${NC}"
            else
                echo -e "  ${RED}❌ Failed to copy files${NC}"
            fi
            continue
        }
        
        # Make shell scripts executable
        find "$DEST_PATH" -name "*.sh" -type f -exec chmod +x {} \; 2>/dev/null || true
        
        echo -e "  ${GREEN}✅ Deployed $FILE_COUNT files to $DESTINATION/${NC}"
        ((REPOS_DEPLOYED++))
        ((TOTAL_FILES+=FILE_COUNT))
    fi
    
    echo ""
done

# Commit deployment changes across all repos (unless dry-run)
if [ "$DRY_RUN" = false ] && [ $REPOS_DEPLOYED -gt 0 ]; then
    echo -e "${BLUE}📝 Committing deployment changes...${NC}"
    echo ""
    
    # Build commit message
    if [ -n "$MESSAGE" ]; then
        FINAL_MESSAGE="deploy folder - $MESSAGE (deployed: $SOURCE -> $DESTINATION)"
    else
        FINAL_MESSAGE="deploy folder - added $SOURCE -> $DESTINATION with $FILE_COUNT files"
    fi
    
    # Run workspace commit script
    if ! ./scripts/workspace-commit-all.sh "$FINAL_MESSAGE"; then
        echo -e "${YELLOW}⚠ Warning: Some commits may have failed${NC}"
    fi
    
    echo ""
fi

# Summary
echo -e "${GREEN}✅ Deployment complete!${NC}"
echo -e "Repositories deployed to: $REPOS_DEPLOYED"
echo -e "Total files deployed: $TOTAL_FILES"

if [ "$DRY_RUN" = true ]; then
    echo -e "${YELLOW}This was a dry run - no files were actually deployed${NC}"
fi