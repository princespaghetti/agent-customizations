---
name: pr-manager
description: Reviews and merges PRs across a GitHub org using gh CLI. Optimized for dependabot PRs with fast-track approval. Use when asked to review PRs, merge dependabot updates, or manage PRs across repos.
---

# PR Manager

Manages PR review and merge workflow across repos in a GitHub org.

## Workflow

### 1. Discovery

```bash
# Get active repos
gh repo list ORG --limit 50 --json nameWithOwner,isArchived --jq '.[] | select(.isArchived == false) | .nameWithOwner'

# List open PRs per repo
gh pr list -R OWNER/REPO --state open --json number,title,author,url,additions,deletions,changedFiles
```

### 2. Preflight Check (per PR)

Only two checks matter:

```bash
# Check mergeable + CI status
gh pr view -R OWNER/REPO NUMBER --json mergeable,title,author,additions,deletions,changedFiles
gh pr checks -R OWNER/REPO NUMBER
```

**Ready to merge if:**
- `mergeable == MERGEABLE` (no conflicts)
- CI checks passing

### 3. Classification

**Dependabot PRs** (fast-track):
- Author login contains "dependabot"
- If CI passes → recommend approve+merge

**Your PRs** (quick review):
- Fetch diff if needed: `gh pr diff -R OWNER/REPO NUMBER`
- Use oracle for review on larger changes

### 4. Present Decision Card

```
OWNER/REPO #123: Bump @types/bun from 1.3.5 to 1.3.6
Author: dependabot[bot] | Size: +2/-2 (1 file) | CI: ✓ | Mergeable: ✓
→ Recommend: APPROVE + MERGE
```

### 5. Execute on Confirmation

```bash
gh pr review -R OWNER/REPO NUMBER --approve
gh pr merge -R OWNER/REPO NUMBER --squash --delete-branch
```

## Example Session

User: "Review my org's PRs"

1. List repos → list open PRs
2. For each PR: check mergeable + CI
3. Show card with recommendation
4. User says "approve-merge" or "skip"
5. Execute

## Defaults

- Org: `princespaghetti`
- Merge strategy: squash
- Delete branch after merge: yes
