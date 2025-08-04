#!/bin/bash

# Commit all changes across all AnyPlatform repositories with a workspace action message
# Usage: ./workspace-commit-all.sh "action description"

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Get action description
ACTION="${1:-backup}"

# Build commit message
COMMIT_MESSAGE="@anyplatform/workspace action - $ACTION"

# Get repository root
WORKSPACE_ROOT=$(dirname "$(dirname "$(realpath "$0")")")
cd "$WORKSPACE_ROOT"

# Find all repositories (excluding workspace itself)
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

if [ -z "$REPO_LIST" ]; then
    echo -e "${RED}❌ No repositories found${NC}"
    exit 1
fi

echo -e "${BLUE}📝 Committing all repositories with workspace action...${NC}"
echo -e "${CYAN}Message: $COMMIT_MESSAGE${NC}"
echo ""

# Track statistics
REPOS_WITH_CHANGES=0
REPOS_WITHOUT_CHANGES=0
REPOS_FAILED=0

# Process each repository
for repo_path in $REPO_LIST; do
    repo_name=$(basename "$repo_path")
    echo -e "${CYAN}→ $repo_name${NC}"
    
    cd "$repo_path"
    
    if [ ! -d .git ]; then
        echo -e "  ${YELLOW}⚠ Not a git repository, skipping${NC}"
        ((REPOS_FAILED++))
        cd "$WORKSPACE_ROOT"
        continue
    fi
    
    # Check for uncommitted changes
    if ! git diff --quiet || ! git diff --cached --quiet; then
        # There are changes to commit
        git add -A
        git commit -m "$COMMIT_MESSAGE" || {
            echo -e "  ${RED}❌ Failed to commit changes${NC}"
            ((REPOS_FAILED++))
            cd "$WORKSPACE_ROOT"
            continue
        }
        echo -e "  ${GREEN}✅ Committed changes${NC}"
        ((REPOS_WITH_CHANGES++))
    else
        # No changes, but force an empty commit for consistency
        git commit --allow-empty -m "$COMMIT_MESSAGE" || {
            echo -e "  ${RED}❌ Failed to create empty commit${NC}"
            ((REPOS_FAILED++))
            cd "$WORKSPACE_ROOT"
            continue
        }
        echo -e "  ${BLUE}✅ Created empty commit (no changes)${NC}"
        ((REPOS_WITHOUT_CHANGES++))
    fi
    
    cd "$WORKSPACE_ROOT"
done

echo ""
echo -e "${GREEN}✅ Workspace commit complete!${NC}"
echo -e "Repos with changes: $REPOS_WITH_CHANGES"
echo -e "Repos without changes: $REPOS_WITHOUT_CHANGES"
if [ $REPOS_FAILED -gt 0 ]; then
    echo -e "${RED}Failed repos: $REPOS_FAILED${NC}"
    exit 1
fi