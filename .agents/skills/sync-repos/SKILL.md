---
name: sync-repos
description: Updates all git repositories in ~/code to latest remote commits. Use when switching machines or syncing local repos.
---

# Sync Repos

Pulls latest changes for all git repositories in `~/code`.

## Workflow

1. Run `scripts/sync-all.sh` to update all repos
2. Review output for any failures (merge conflicts, auth issues)

## Manual Usage

```bash
scripts/sync-all.sh
```

The script will:
- Find all git repositories in ~/code
- Pull latest changes from the default remote branch
- Report success/failure for each repo
