#!/usr/bin/env bash
set -euo pipefail

CODE_DIR="${HOME}/code"
failures=0

echo "Syncing all git repos in ${CODE_DIR}..."
echo

for dir in "${CODE_DIR}"/*/; do
    if [ -d "${dir}.git" ]; then
        repo_name=$(basename "$dir")
        echo "=== ${repo_name} ==="
        cd "$dir"
        if [ -n "$(git status --porcelain)" ]; then
            echo "⊘ Skipped (dirty working tree)"
        elif git pull --ff-only 2>&1; then
            echo "✓ Updated"
        else
            echo "✗ Failed (may need manual intervention)"
            ((failures++)) || true
        fi
        echo
    fi
done

echo "Done."
exit $failures
