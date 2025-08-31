#!/bin/bash

# Script: wtree
# Purpose: Create a git worktree from a branch search pattern
# Usage: wtree <search-pattern>

set -e

# Color codes for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored output
print_error() {
    echo -e "${RED}Error: $1${NC}" >&2
}

print_success() {
    echo -e "${GREEN}✓ $1${NC}"
}

print_info() {
    echo -e "${BLUE}→ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠ $1${NC}"
}

# Check if search pattern is provided
if [ $# -eq 0 ]; then
    print_error "No search pattern provided"
    echo "Usage: wtree <search-pattern>"
    echo "Example: wtree PROJ-123"
    exit 1
fi

SEARCH_PATTERN="$1"
PATTERN_UPPER=$(echo "$SEARCH_PATTERN" | tr '[:lower:]' '[:upper:]')

# Check if we're in a git repository
if ! git rev-parse --git-dir > /dev/null 2>&1; then
    print_error "Not in a git repository"
    echo "This command must be run from within a git repository"
    exit 1
fi

# Get the repository root
REPO_ROOT=$(git rev-parse --show-toplevel)
print_info "Repository root: $REPO_ROOT"

# Get the main/master branch name
DEFAULT_BRANCH=$(git symbolic-ref refs/remotes/origin/HEAD 2>/dev/null | sed 's@^refs/remotes/origin/@@' || echo "main")
print_info "Default branch: $DEFAULT_BRANCH"

# Fetch latest changes from remote
print_info "Fetching latest changes from remote..."
git fetch --all --prune

# Search for branches containing the search pattern (case-insensitive)
print_info "Searching for branches containing pattern: $SEARCH_PATTERN"

# Search in both local and remote branches
MATCHING_BRANCHES=$(git branch -a --list "*${SEARCH_PATTERN}*" "*${PATTERN_UPPER}*" 2>/dev/null | sed 's/^[* ]*//' | sed 's/^remotes\///' | sort -u)

if [ -z "$MATCHING_BRANCHES" ]; then
    print_error "No branch found containing search pattern: $SEARCH_PATTERN"
    echo "Searched for branches containing: ${SEARCH_PATTERN} or ${PATTERN_UPPER}"
    echo ""
    echo "Available branches containing similar patterns:"
    git branch -a | grep -i "${SEARCH_PATTERN%%[-_]*}" | head -10 || echo "  None found"
    exit 1
fi

# Count matching branches
BRANCH_COUNT=$(echo "$MATCHING_BRANCHES" | wc -l | tr -d ' ')

if [ "$BRANCH_COUNT" -gt 1 ]; then
    print_warning "Multiple branches found containing pattern $SEARCH_PATTERN:"
    echo "$MATCHING_BRANCHES" | nl -w2 -s'. '
    echo ""
    read -p "Enter the number of the branch to use (1-$BRANCH_COUNT): " BRANCH_SELECTION
    
    if ! [[ "$BRANCH_SELECTION" =~ ^[0-9]+$ ]] || [ "$BRANCH_SELECTION" -lt 1 ] || [ "$BRANCH_SELECTION" -gt "$BRANCH_COUNT" ]; then
        print_error "Invalid selection"
        exit 1
    fi
    
    SELECTED_BRANCH=$(echo "$MATCHING_BRANCHES" | sed -n "${BRANCH_SELECTION}p")
else
    SELECTED_BRANCH=$(echo "$MATCHING_BRANCHES" | head -1)
fi

# Clean up branch name (remove origin/ prefix if present)
BRANCH_NAME=$(echo "$SELECTED_BRANCH" | sed 's/^origin\///')
print_success "Selected branch: $BRANCH_NAME"

# Define worktree location
WORKTREES_DIR="${REPO_ROOT}/../worktrees"
WORKTREE_PATH="${WORKTREES_DIR}/${PATTERN_UPPER}"

# Create worktrees directory if it doesn't exist
if [ ! -d "$WORKTREES_DIR" ]; then
    print_info "Creating worktrees directory: $WORKTREES_DIR"
    mkdir -p "$WORKTREES_DIR"
fi

# Check if worktree already exists
if [ -d "$WORKTREE_PATH" ]; then
    print_warning "Worktree already exists at: $WORKTREE_PATH"
    read -p "Do you want to navigate to the existing worktree? (y/n): " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        print_success "Navigating to existing worktree..."
        cd "$WORKTREE_PATH"
        exec $SHELL
    else
        print_info "Exiting without changes"
        exit 0
    fi
fi

# Create the worktree
print_info "Creating worktree at: $WORKTREE_PATH"

# Check if branch exists locally
if git show-ref --verify --quiet "refs/heads/$BRANCH_NAME"; then
    # Local branch exists
    git worktree add "$WORKTREE_PATH" "$BRANCH_NAME"
else
    # Create from remote branch
    git worktree add "$WORKTREE_PATH" -b "$BRANCH_NAME" "origin/$BRANCH_NAME"
fi

print_success "Worktree created successfully!"

# Navigate to the worktree
print_info "Navigating to worktree: $WORKTREE_PATH"
cd "$WORKTREE_PATH"

# Pull latest changes
print_info "Pulling latest changes..."
git pull origin "$BRANCH_NAME" 2>/dev/null || true

print_success "Setup complete! You are now in the worktree for pattern $PATTERN_UPPER"
echo ""
echo "Current directory: $(pwd)"
echo "Current branch: $(git branch --show-current)"
echo ""
echo "To remove this worktree later, run:"
echo "  git worktree remove $WORKTREE_PATH"

# Start a new shell in the worktree directory
exec $SHELL