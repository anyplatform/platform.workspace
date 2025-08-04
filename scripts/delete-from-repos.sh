#!/bin/bash

# Delete files from AnyPlatform repositories
# Usage: ./delete-from-repos.sh -f "file1,file2" [-r "repo1,repo2"] [-m "commit message"]

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Default values
FILES=""
REPOS=""
MESSAGE=""
DRY_RUN=false
SKIP_BACKUP=false

# Function to print usage
usage() {
    echo "Usage: $0 -f \"file1,file2\" [-r \"repo1,repo2\"] [-m \"commit message\"] [--dry-run] [--skip-backup]"
    echo ""
    echo "Options:"
    echo "  -f, --files      Comma-separated list of files/paths to delete (required)"
    echo "  -r, --repos      Comma-separated list of specific repos (default: all)"
    echo "  -m, --message    Additional commit message (optional)"
    echo "  --dry-run        Show what would be deleted without making changes"
    echo "  --skip-backup    Skip the safety backup commit (not recommended)"
    echo "  -h, --help       Show this help message"
    echo ""
    echo "Examples:"
    echo "  $0 -f \"claude-hook-wrapper.sh,pushover-notify.sh\""
    echo "  $0 -f \"scripts/old-script.sh\" -r \"platform.demo,platform.examples\""
    echo "  $0 -f \"*.tmp\" --dry-run"
    echo ""
    echo "Note: By default, creates a backup commit in all repos before deletion"
    exit 1
}

# Parse arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        -f|--files)
            FILES="$2"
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
if [ -z "$FILES" ]; then
    echo -e "${RED}❌ Error: Files to delete must be specified with -f${NC}"
    usage
fi

# Get repository root
WORKSPACE_ROOT=$(dirname "$(dirname "$(realpath "$0")")")
cd "$WORKSPACE_ROOT"

# Create backup commit first (unless skipped or dry-run)
if [ "$DRY_RUN" = false ] && [ "$SKIP_BACKUP" = false ]; then
    echo -e "${BLUE}🔒 Creating backup commit in all repositories...${NC}"
    echo ""
    
    # Build files list for backup message
    FILES_DESC=$(echo "$FILES" | tr ',' ' ')
    
    # Run workspace commit script
    if ! ./scripts/workspace-commit-all.sh "pre-delete backup - preparing to delete: $FILES_DESC"; then
        echo -e "${RED}❌ Failed to create backup commits${NC}"
        echo -e "Aborting deletion for safety. Use --skip-backup to bypass (not recommended)."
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

# Convert comma-separated files to array
IFS=',' read -ra FILE_ARRAY <<< "$FILES"

echo -e "${BLUE}🗑️  Deleting files from repositories...${NC}"
if [ "$DRY_RUN" = true ]; then
    echo -e "${YELLOW}DRY RUN MODE - No changes will be made${NC}"
fi
echo ""

# Track statistics
TOTAL_DELETED=0
TOTAL_NOT_FOUND=0

# Process each repository
for repo_path in $REPO_LIST; do
    repo_name=$(basename "$repo_path")
    echo -e "${CYAN}→ $repo_name${NC}"
    
    FILES_DELETED=false
    FILES_TO_DELETE=""
    
    for file in "${FILE_ARRAY[@]}"; do
        file=$(echo "$file" | xargs) # Trim whitespace
        file_path="$repo_path/$file"
        
        # Check if file exists (handling wildcards)
        if ls $file_path 2>/dev/null 1>/dev/null; then
            if [ "$DRY_RUN" = true ]; then
                echo -e "  ${BLUE}Would delete: $file${NC}"
            else
                rm -f $file_path
                echo -e "  ${GREEN}✅ Deleted: $file${NC}"
            fi
            FILES_DELETED=true
            FILES_TO_DELETE="$FILES_TO_DELETE $file"
            ((TOTAL_DELETED++))
        else
            echo -e "  ${YELLOW}⚠ Not found: $file${NC}"
            ((TOTAL_NOT_FOUND++))
        fi
    done
    
    # Don't commit yet - we'll do a workspace-wide commit at the end
    cd "$WORKSPACE_ROOT"
    
    echo ""
done

# Commit deletion changes across all repos (unless dry-run)
if [ "$DRY_RUN" = false ] && [ $TOTAL_DELETED -gt 0 ]; then
    echo -e "${BLUE}📝 Committing deletion changes...${NC}"
    echo ""
    
    # Build commit message
    FILES_DESC=$(echo "$FILES" | tr ',' ' ')
    if [ -n "$MESSAGE" ]; then
        FINAL_MESSAGE="delete files - $MESSAGE (deleted: $FILES_DESC)"
    else
        FINAL_MESSAGE="delete files - removed: $FILES_DESC"
    fi
    
    # Run workspace commit script
    if ! ./scripts/workspace-commit-all.sh "$FINAL_MESSAGE"; then
        echo -e "${YELLOW}⚠ Warning: Some commits may have failed${NC}"
    fi
    
    echo ""
fi

# Summary
echo -e "${GREEN}✅ Deletion complete!${NC}"
echo -e "Files deleted: $TOTAL_DELETED"
echo -e "Files not found: $TOTAL_NOT_FOUND"

if [ "$DRY_RUN" = true ]; then
    echo -e "${YELLOW}This was a dry run - no files were actually deleted${NC}"
fi