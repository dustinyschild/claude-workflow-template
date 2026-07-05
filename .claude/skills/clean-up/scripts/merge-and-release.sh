#!/usr/bin/env bash
# merge-and-release.sh <PR#>
# Merges a ready PR, fast-forwards local main, and deletes the local feature branch.
# Does NOT pack — that's a separate pack-fieldqueue skill invocation against main.
set -euo pipefail

PR="${1:-}"
if [ -z "$PR" ]; then
  echo "usage: merge-and-release.sh <PR#>" >&2
  exit 2
fi

BRANCH="$(gh pr view "$PR" --json headRefName -q '.headRefName')"

gh pr merge "$PR" --merge --delete-branch

git checkout main
git pull --ff-only

if git show-ref --verify --quiet "refs/heads/${BRANCH}"; then
  git branch -d "$BRANCH"
fi

echo "MERGED_BRANCH=$BRANCH"
