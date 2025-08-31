# wtree - Branch Pattern to Git Worktree Script

A bash script that automatically creates git worktrees based on branch search patterns. Simply provide a search pattern, and the script will find matching branches, create a worktree, and navigate you there.

## Features

- 🔍 **Smart branch detection** - Searches both local and remote branches for search patterns (case-insensitive)
- 📁 **Automatic worktree management** - Creates worktrees in `../worktrees/` directory
- 🌳 **Multi-branch support** - Handles cases where multiple branches match the same search pattern
- 🚀 **One-command workflow** - From search pattern to working directory in seconds
- ⚡ **Global access** - Use from any git repository on your system
- 🎨 **Colored output** - Clear visual feedback with color-coded messages
- 🔄 **Latest updates** - Automatically fetches and pulls latest changes

## Installation

### 1. Download the script
Save `wtree.sh` to a location like `~/bin/wtree`:
```bash
mkdir -p ~/bin
# Copy wtree.sh to ~/bin/wtree
chmod +x ~/bin/wtree
```

### 2. Make it globally accessible

**Option A: Add to PATH (recommended)**
```bash
# Add this line to your ~/.zshrc or ~/.bash_profile
export PATH="$HOME/bin:$PATH"

# Reload your shell
source ~/.zshrc  # or source ~/.bash_profile
```

**Option B: Create symlink**
```bash
sudo ln -s ~/bin/wtree /usr/local/bin/wtree
```

## Usage

Navigate to any git repository and run:
```bash
wtree <search-pattern>
```

### Examples

```bash
# Create worktree for Jira ticket PROJ-456
wtree PROJ-456

# Feature branches
wtree user-auth
wtree shopping-cart

# Bug fix branches
wtree memory-leak
wtree Bug-101

# Hotfix branches
wtree critical-security

# User story branches
wtree US-789

# Works with partial matches too
wtree feat-789
wtree auth
```

## How it Works

1. **Validates environment** - Ensures you're in a git repository
2. **Searches for branches** - Looks for branches containing the search pattern in both local and remote repositories
3. **Handles multiple matches** - If multiple branches are found, presents a selection menu
4. **Creates worktree** - Sets up a new worktree at `../worktrees/PATTERN-NAME/`
5. **Checks out branch** - Automatically switches to the correct branch
6. **Pulls latest changes** - Ensures you have the most recent code
7. **Navigates to worktree** - Opens a new shell session in the worktree directory

## Directory Structure

The script creates worktrees relative to your repository root:
```
your-project/
├── .git/
├── src/
└── ...
worktrees/           # Created automatically
├── PROJ-123/        # Worktree for pattern PROJ-123
├── USER-AUTH/       # Worktree for pattern user-auth
├── MEMORY-LEAK/     # Worktree for pattern memory-leak
└── CRITICAL-SECURITY/ # Worktree for pattern critical-security
```

## Branch Naming Patterns

The script works with any branch naming convention. Here are some examples:

**Ticket-based naming:**
- ✅ `feature/PROJ-123-add-login`
- ✅ `PROJ-123`
- ✅ `proj-123-bugfix`
- ✅ `feat/PROJ-123`

**Feature-based naming:**
- ✅ `feature/user-authentication`
- ✅ `feat/shopping-cart`
- ✅ `user-auth`
- ✅ `shopping-cart-enhancement`

**Bug fix naming:**
- ✅ `bugfix/memory-leak`
- ✅ `fix/database-connection`
- ✅ `hotfix/critical-security-patch`

**User story naming:**
- ✅ `us/US-456-checkout-flow`
- ✅ `story/user-profile`
- ✅ `US-789`

## Error Handling

The script provides helpful error messages for common issues:
- Not in a git repository
- No search pattern provided
- Branch not found
- Invalid selections

## Managing Worktrees

### List all worktrees
```bash
git worktree list
```

### Remove a worktree
```bash
# When you're done with the work
git worktree remove ../worktrees/PATTERN-NAME
```

### Navigate to existing worktree
If a worktree already exists, the script will offer to navigate to it instead of creating a new one.

## Troubleshooting

### Branch not found
- Ensure your branch names include the search pattern
- Try with different case variations
- Check if the branch exists: `git branch -a | grep PATTERN`

### Permission issues
- Ensure the script is executable: `chmod +x ~/bin/wtree`
- Check PATH configuration: `echo $PATH`

### Git repository errors
- Confirm you're in a git repository: `git status`
- Ensure remote is configured: `git remote -v`

## Requirements

- Git 2.5+ (for `git worktree` support)
- Bash shell
- macOS or Linux

## Contributing

This script was designed to work with any git workflow and branch naming convention. Whether you use Jira tickets, GitHub issues, feature names, or any other pattern, the script adapts to your team's naming conventions.