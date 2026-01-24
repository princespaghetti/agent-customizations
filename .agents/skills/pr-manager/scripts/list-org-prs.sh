#!/bin/bash
# List all open PRs across an org's non-archived repos
# Usage: ./list-org-prs.sh ORG_NAME

ORG="${1:-princespaghetti}"

# Get all non-archived repos
repos=$(gh repo list "$ORG" --limit 100 --json nameWithOwner,isArchived --jq '.[] | select(.isArchived == false) | .nameWithOwner')

for repo in $repos; do
  prs=$(gh pr list -R "$repo" --state open --json number,title,author,isDraft,mergeable,url,additions,deletions,changedFiles 2>/dev/null)
  
  # Only output if there are open PRs
  if [ "$prs" != "[]" ] && [ -n "$prs" ]; then
    echo "=== $repo ==="
    echo "$prs" | jq -c '.[]'
  fi
done
